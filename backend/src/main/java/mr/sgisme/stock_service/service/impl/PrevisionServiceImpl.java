package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.HistoriqueConsoPoint;
import mr.sgisme.stock_service.dto.PrevisionArticleResponse;
import mr.sgisme.stock_service.dto.PrevisionRequest;
import mr.sgisme.stock_service.dto.PrevisionResponse;
import mr.sgisme.stock_service.dto.PrevisionResumeResponse;
import mr.sgisme.stock_service.entity.Article;
import mr.sgisme.stock_service.entity.MouvementStock;
import mr.sgisme.stock_service.entity.Prevision;
import mr.sgisme.stock_service.enums.TypeMouvement;
import mr.sgisme.stock_service.exception.ForbiddenException;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.PrevisionMapper;
import mr.sgisme.stock_service.repository.ArticleRepository;
import mr.sgisme.stock_service.repository.MouvementStockRepository;
import mr.sgisme.stock_service.repository.PrevisionRepository;
import mr.sgisme.stock_service.repository.StockRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.PrevisionService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class PrevisionServiceImpl implements PrevisionService {

    /** Fenêtre d'analyse par défaut (en jours) si le paramètre {@code ?jours} est absent. */
    private static final int FENETRE_DEFAUT_JOURS = 90;
    /** Bornes de sécurité sur la fenêtre demandée. */
    private static final int FENETRE_MIN_JOURS = 1;
    private static final int FENETRE_MAX_JOURS = 3650; // ~10 ans

    /** Période cible (en jours) que doit couvrir la quantité de réappro suggérée. */
    private static final int COUVERTURE_CIBLE_JOURS = 30;

    /** Taille d'un "bucket" de la série historique : 1 semaine. */
    private static final int BUCKET_JOURS = 7;

    private final PrevisionRepository repository;
    private final PrevisionMapper mapper;
    private final CurrentUserContext currentUser;
    private final ArticleRepository articleRepository;
    private final MouvementStockRepository mouvementRepository;
    private final StockRepository stockRepository;

    // =====================================================================
    //  CRUD historique (prévisions persistées) — conservé tel quel.
    // =====================================================================

    @Override
    @Transactional(readOnly = true)
    public List<PrevisionResponse> findAll() {
        Long entrepriseId = currentUser.resolveBusinessFilterEntrepriseId();
        List<Prevision> previsions = (entrepriseId == null)
                ? repository.findAll()
                : repository.findByEntrepriseId(entrepriseId);
        return mapper.toResponseList(previsions);
    }

    @Override
    @Transactional(readOnly = true)
    public PrevisionResponse findById(Long id) {
        return mapper.toResponse(get(id));
    }

    @Override
    public PrevisionResponse create(PrevisionRequest request) {
        Prevision entity = mapper.toEntity(request);
        entity.setEntrepriseId(currentUser.resolveCreateEntrepriseId(request.getEntrepriseId()));
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public PrevisionResponse update(Long id, PrevisionRequest request) {
        Prevision entity = get(id);
        mapper.update(request, entity);
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public void delete(Long id) {
        // Isolation multi-entreprise : 404 si absente OU appartenant à une autre entreprise.
        get(id);
        repository.deleteById(id);
    }

    /**
     * Charge une prévision persistée en respectant l'isolation multi-entreprise : une
     * prévision d'une autre entreprise est traitée comme introuvable (404).
     */
    private Prevision get(Long id) {
        Prevision entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Prevision introuvable : " + id));
        if (currentUser.isForeignBusinessResource(entity.getEntrepriseId())) {
            throw new ResourceNotFoundException("Prevision introuvable : " + id);
        }
        return entity;
    }

    // =====================================================================
    //  Prévision calculée à la volée (vraie logique métier).
    //
    //  Algorithme (moyenne mobile simple, défendable) :
    //   - fenêtre = N derniers jours (N = paramètre `jours`, 90 par défaut) ;
    //   - consommationTotale = somme des quantités SORTIE de l'article sur la fenêtre ;
    //   - consoMoyJournaliere = consommationTotale / N   (on divise par la TAILLE de la
    //       fenêtre, pas par l'écart 1ère/dernière sortie : c'est plus robuste — une seule
    //       grosse sortie ne gonfle pas artificiellement le rythme, et les jours sans sortie
    //       comptent comme conso nulle, ce qui reflète la réalité d'un réappro) ;
    //   - joursAvantRupture = stockActuel / consoJour  (null si consoJour = 0) ;
    //   - dateRuptureEstimee = aujourd'hui + joursAvantRupture (null si consoJour = 0) ;
    //   - quantiteReapproSuggeree = max(0, ceil(consoJour * 30 + seuilMin - stockActuel)) ;
    //   - fiabilite : FAIBLE / MOYENNE / BONNE selon le volume et l'étalement des sorties.
    // =====================================================================

    @Override
    @Transactional(readOnly = true)
    public PrevisionArticleResponse calculerPourArticle(Long articleId, Integer jours) {
        int fenetre = normaliserFenetre(jours);

        Article article = articleRepository.findById(articleId)
                .orElseThrow(() -> new ResourceNotFoundException("Article introuvable : " + articleId));

        // Isolation multi-entreprise : un utilisateur ne calcule que pour SES articles ;
        // le SUPER_ADMIN (NO_BUSINESS_ACCESS) n'a aucun accès aux données métier -> 403.
        Long filtre = currentUser.resolveBusinessFilterEntrepriseId();
        if (filtre != null && !filtre.equals(article.getEntrepriseId())) {
            throw new ForbiddenException("Accès interdit à la prévision de cet article.");
        }

        return calculer(article, fenetre, filtre);
    }

    @Override
    @Transactional(readOnly = true)
    public List<PrevisionResumeResponse> calculerResume(Integer jours) {
        int fenetre = normaliserFenetre(jours);
        Long filtre = currentUser.resolveBusinessFilterEntrepriseId();

        // SUPER_ADMIN : pas d'accès aux données métier -> liste vide (cohérent avec les autres listes).
        if (filtre != null && filtre.equals(CurrentUserContext.NO_BUSINESS_ACCESS)) {
            return List.of();
        }

        List<Article> articles = (filtre == null)
                ? articleRepository.findAll()
                : articleRepository.findByEntrepriseId(filtre);

        List<PrevisionResumeResponse> resume = new ArrayList<>(articles.size());
        for (Article article : articles) {
            PrevisionArticleResponse p = calculer(article, fenetre, filtre);
            resume.add(PrevisionResumeResponse.builder()
                    .articleId(p.getArticleId())
                    .articleNom(p.getArticleNom())
                    .stockActuel(p.getStockActuel())
                    .seuilMin(p.getSeuilMin())
                    .consommationMoyenneJournaliere(p.getConsommationMoyenneJournaliere())
                    .joursAvantRupture(p.getJoursAvantRupture())
                    .dateRuptureEstimee(p.getDateRuptureEstimee())
                    .fiabilite(p.getFiabilite())
                    .statut(determinerStatut(p))
                    .build());
        }
        return resume;
    }

    // ---------------------------------------------------------------------
    //  Cœur du calcul, partagé par les deux endpoints.
    // ---------------------------------------------------------------------

    private PrevisionArticleResponse calculer(Article article, int fenetre, Long filtre) {
        LocalDate aujourdHui = LocalDate.now();
        LocalDate debutFenetre = aujourdHui.minusDays(fenetre - 1L);
        LocalDateTime since = debutFenetre.atStartOfDay();

        // filtre == null -> pas de restriction entreprise (Swagger permissif) ;
        // sinon == article.entrepriseId (déjà vérifié pour l'endpoint single).
        Long entrepriseFiltre = (filtre == null) ? null : article.getEntrepriseId();

        List<MouvementStock> sorties = mouvementRepository.findSortiesPourPrevision(
                article.getId(), TypeMouvement.SORTIE, entrepriseFiltre, since);

        int consommationTotale = sorties.stream().mapToInt(MouvementStock::getQuantite).sum();
        int nombreSorties = sorties.size();

        int stockActuel = stockRepository.sumQuantiteByArticleId(article.getId());
        int seuilMin = article.getSeuilMin();

        // Consommation moyenne journalière sur la fenêtre (jours creux inclus -> rythme réel).
        double consoJour = (double) consommationTotale / fenetre;
        double consoHebdo = consoJour * 7.0;

        Long joursAvantRupture = null;
        LocalDate dateRupture = null;
        if (consoJour > 0) {
            joursAvantRupture = (long) Math.floor(stockActuel / consoJour);
            dateRupture = aujourdHui.plusDays(joursAvantRupture);
        }

        // Réappro pour couvrir COUVERTURE_CIBLE_JOURS de conso + reconstituer le seuil mini.
        double besoin = consoJour * COUVERTURE_CIBLE_JOURS + seuilMin - stockActuel;
        int quantiteReappro = (int) Math.max(0, Math.ceil(besoin));

        return PrevisionArticleResponse.builder()
                .articleId(article.getId())
                .articleNom(article.getDesignation())
                .stockActuel(stockActuel)
                .seuilMin(seuilMin)
                .fenetreJours(fenetre)
                .nombreSorties(nombreSorties)
                .consommationTotale(consommationTotale)
                .consommationMoyenneJournaliere(arrondi4(consoJour))
                .consommationMoyenneHebdo(arrondi4(consoHebdo))
                .joursAvantRupture(joursAvantRupture)
                .dateRuptureEstimee(dateRupture)
                .quantiteReapproSuggeree(quantiteReappro)
                .fiabilite(evaluerFiabilite(sorties, nombreSorties))
                .historiqueConso(construireHistorique(sorties, debutFenetre, aujourdHui))
                .build();
    }

    /**
     * Série hebdomadaire continue (zéros inclus) couvrant toute la fenêtre, pour le graphique.
     * Chaque point = somme des SORTIES sur la semaine {@code [debut, debut+7[}.
     */
    private List<HistoriqueConsoPoint> construireHistorique(List<MouvementStock> sorties,
                                                            LocalDate debutFenetre, LocalDate aujourdHui) {
        List<HistoriqueConsoPoint> points = new ArrayList<>();
        for (LocalDate debutBucket = debutFenetre; !debutBucket.isAfter(aujourdHui);
             debutBucket = debutBucket.plusDays(BUCKET_JOURS)) {
            final LocalDate borneBasse = debutBucket;
            final LocalDate borneHaute = debutBucket.plusDays(BUCKET_JOURS); // exclusive
            int quantite = sorties.stream()
                    .filter(m -> {
                        LocalDate d = m.getDateMouvement().toLocalDate();
                        return !d.isBefore(borneBasse) && d.isBefore(borneHaute);
                    })
                    .mapToInt(MouvementStock::getQuantite)
                    .sum();
            points.add(new HistoriqueConsoPoint(borneBasse.toString(), quantite));
        }
        return points;
    }

    /**
     * Indicateur de confiance simple, fondé sur le volume et l'étalement des sorties :
     * <ul>
     *   <li>FAIBLE : moins de 3 sorties OU historique réel (1ère->dernière sortie) &lt; 14 jours ;</li>
     *   <li>BONNE : au moins 8 sorties ET étalées sur au moins 30 jours ;</li>
     *   <li>MOYENNE : entre les deux.</li>
     * </ul>
     */
    private String evaluerFiabilite(List<MouvementStock> sorties, int nombreSorties) {
        if (nombreSorties < 3) {
            return "FAIBLE";
        }
        // sorties est trié par date croissante (cf. requête).
        long etalementJours = ChronoUnit.DAYS.between(
                sorties.get(0).getDateMouvement().toLocalDate(),
                sorties.get(sorties.size() - 1).getDateMouvement().toLocalDate());
        if (etalementJours < 14) {
            return "FAIBLE";
        }
        if (nombreSorties >= 8 && etalementJours >= 30) {
            return "BONNE";
        }
        return "MOYENNE";
    }

    /** Statut de risque pour le tableau de synthèse. */
    private String determinerStatut(PrevisionArticleResponse p) {
        if (p.getStockActuel() <= 0) {
            return "RUPTURE";
        }
        Long jours = p.getJoursAvantRupture();
        if (p.getStockActuel() <= p.getSeuilMin() || (jours != null && jours <= 7)) {
            return "CRITIQUE";
        }
        if (jours != null && jours <= 30) {
            return "A_SURVEILLER";
        }
        return "OK";
    }

    private int normaliserFenetre(Integer jours) {
        if (jours == null) {
            return FENETRE_DEFAUT_JOURS;
        }
        return Math.min(FENETRE_MAX_JOURS, Math.max(FENETRE_MIN_JOURS, jours));
    }

    private double arrondi4(double v) {
        return Math.round(v * 10_000.0) / 10_000.0;
    }
}
