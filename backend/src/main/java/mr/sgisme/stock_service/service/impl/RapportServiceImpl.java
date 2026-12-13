package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.ArticleSousSeuilPoint;
import mr.sgisme.stock_service.dto.MouvementJourPoint;
import mr.sgisme.stock_service.dto.MouvementTypePoint;
import mr.sgisme.stock_service.dto.RapportSyntheseResponse;
import mr.sgisme.stock_service.dto.TopArticlePoint;
import mr.sgisme.stock_service.dto.ValeurCategoriePoint;
import mr.sgisme.stock_service.enums.StatutAlerte;
import mr.sgisme.stock_service.enums.TypeMouvement;
import mr.sgisme.stock_service.repository.AlerteRepository;
import mr.sgisme.stock_service.repository.ArticleRepository;
import mr.sgisme.stock_service.repository.EntrepotRepository;
import mr.sgisme.stock_service.repository.MouvementStockRepository;
import mr.sgisme.stock_service.repository.StockRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.RapportService;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class RapportServiceImpl implements RapportService {

    /** Fenêtre d'analyse par défaut (en jours) si le paramètre {@code ?jours} est absent. */
    private static final int FENETRE_DEFAUT_JOURS = 30;
    private static final int FENETRE_MIN_JOURS = 1;
    private static final int FENETRE_MAX_JOURS = 365;

    /** Fenêtre fixe du KPI "mouvements 30 jours" de la synthèse. */
    private static final int SYNTHESE_FENETRE_JOURS = 30;

    private static final int LIMIT_DEFAUT = 10;
    private static final int LIMIT_MIN = 1;
    private static final int LIMIT_MAX = 100;

    private final CurrentUserContext currentUser;
    private final ArticleRepository articleRepository;
    private final EntrepotRepository entrepotRepository;
    private final AlerteRepository alerteRepository;
    private final StockRepository stockRepository;
    private final MouvementStockRepository mouvementRepository;

    // =====================================================================
    //  1. Synthèse (KPI agrégés).
    // =====================================================================

    @Override
    public RapportSyntheseResponse synthese() {
        Long eid = filtre();
        LocalDateTime since30j = LocalDate.now().minusDays(SYNTHESE_FENETRE_JOURS - 1L).atStartOfDay();

        return RapportSyntheseResponse.builder()
                .nbArticles(articleRepository.countParEntreprise(eid))
                .nbEntrepots(entrepotRepository.countParEntreprise(eid))
                .nbAlertesActives(alerteRepository.countParStatut(eid, StatutAlerte.NON_LUE))
                .valeurStockTotale(nz(stockRepository.valeurStockTotale(eid)))
                .nbArticlesSousSeuil(articleRepository.countSousSeuil(eid))
                .nbMouvements30j(mouvementRepository.countDepuis(eid, since30j))
                .build();
    }

    // =====================================================================
    //  2. Mouvements par jour (série continue entrées vs sorties).
    // =====================================================================

    @Override
    public List<MouvementJourPoint> mouvementsParJour(Integer jours) {
        int fenetre = normaliserFenetre(jours);
        Long eid = filtre();
        LocalDate debut = LocalDate.now().minusDays(fenetre - 1L);
        LocalDate fin = LocalDate.now();
        LocalDateTime since = debut.atStartOfDay();

        // Squelette continu : un point par jour, à zéro, indexé par date.
        Map<LocalDate, MouvementJourPoint> parDate = new LinkedHashMap<>();
        for (LocalDate d = debut; !d.isAfter(fin); d = d.plusDays(1)) {
            parDate.put(d, MouvementJourPoint.builder().date(d.toString()).build());
        }

        List<Object[]> rows = mouvementRepository.aggregateParJourEtType(
                eid, since, List.of(TypeMouvement.ENTREE, TypeMouvement.SORTIE));
        for (Object[] r : rows) {
            LocalDate d = LocalDate.of(asInt(r[0]), asInt(r[1]), asInt(r[2]));
            MouvementJourPoint p = parDate.get(d);
            if (p == null) {
                continue; // garde-fou : ne devrait pas arriver (date dans la fenêtre)
            }
            TypeMouvement type = (TypeMouvement) r[3];
            long nombre = asLong(r[4]);
            long quantite = asLong(r[5]);
            if (type == TypeMouvement.ENTREE) {
                p.setNbEntrees(nombre);
                p.setQuantiteEntree(quantite);
            } else {
                p.setNbSorties(nombre);
                p.setQuantiteSortie(quantite);
            }
        }
        return new ArrayList<>(parDate.values());
    }

    // =====================================================================
    //  3. Mouvements par type (4 types, zéros inclus).
    // =====================================================================

    @Override
    public List<MouvementTypePoint> mouvementsParType(Integer jours) {
        int fenetre = normaliserFenetre(jours);
        Long eid = filtre();
        LocalDateTime since = LocalDate.now().minusDays(fenetre - 1L).atStartOfDay();

        Map<TypeMouvement, MouvementTypePoint> parType = new EnumMap<>(TypeMouvement.class);
        for (TypeMouvement t : TypeMouvement.values()) {
            parType.put(t, MouvementTypePoint.builder().type(t.name()).build());
        }
        for (Object[] r : mouvementRepository.aggregateParType(eid, since)) {
            TypeMouvement type = (TypeMouvement) r[0];
            MouvementTypePoint p = parType.get(type);
            p.setNombre(asLong(r[1]));
            p.setQuantiteTotale(asLong(r[2]));
        }
        return new ArrayList<>(parType.values());
    }

    // =====================================================================
    //  4. Top articles (mouvements | sorties | valeur).
    // =====================================================================

    @Override
    public List<TopArticlePoint> topArticles(String critere, Integer jours, Integer limit) {
        Long eid = filtre();
        Pageable page = PageRequest.of(0, normaliserLimit(limit));
        String c = (critere == null) ? "mouvements" : critere.trim().toLowerCase();

        List<Object[]> rows;
        switch (c) {
            case "valeur" -> rows = stockRepository.topArticlesParValeur(eid, page);
            case "sorties" -> {
                LocalDateTime since = LocalDate.now().minusDays(normaliserFenetre(jours) - 1L).atStartOfDay();
                rows = mouvementRepository.topArticlesParSorties(eid, TypeMouvement.SORTIE, since, page);
            }
            case "mouvements" -> {
                LocalDateTime since = LocalDate.now().minusDays(normaliserFenetre(jours) - 1L).atStartOfDay();
                rows = mouvementRepository.topArticlesParMouvements(eid, since, page);
            }
            default -> throw new IllegalArgumentException(
                    "Critère invalide : " + critere + " (attendu : mouvements | sorties | valeur)");
        }

        List<TopArticlePoint> result = new ArrayList<>(rows.size());
        for (Object[] r : rows) {
            result.add(TopArticlePoint.builder()
                    .articleId(asLong(r[0]))
                    .articleNom((String) r[1])
                    .valeur(asBigDecimal(r[2]))
                    .build());
        }
        return result;
    }

    // =====================================================================
    //  5. Valeur du stock par catégorie.
    // =====================================================================

    @Override
    public List<ValeurCategoriePoint> valeurStockParCategorie() {
        Long eid = filtre();
        List<Object[]> rows = stockRepository.valeurStockParCategorie(eid);

        List<ValeurCategoriePoint> result = new ArrayList<>(rows.size());
        for (Object[] r : rows) {
            Long categorieId = (r[0] == null) ? null : asLong(r[0]);
            String nom = (r[1] == null) ? "Sans catégorie" : (String) r[1];
            result.add(ValeurCategoriePoint.builder()
                    .categorieId(categorieId)
                    .categorieNom(nom)
                    .valeur(asBigDecimal(r[2]))
                    .build());
        }
        // Tri décroissant par valeur (graphique donut/barres).
        result.sort((a, b) -> b.getValeur().compareTo(a.getValeur()));
        return result;
    }

    // =====================================================================
    //  6. Articles sous le seuil (rapport "à réapprovisionner").
    // =====================================================================

    @Override
    public List<ArticleSousSeuilPoint> articlesSousSeuil() {
        Long eid = filtre();
        List<Object[]> rows = articleRepository.articlesAvecStockTotal(eid);

        List<ArticleSousSeuilPoint> result = new ArrayList<>();
        for (Object[] r : rows) {
            long stockTotal = asLong(r[2]);
            int seuilMin = asInt(r[3]);
            if (stockTotal > seuilMin) {
                continue; // pas sous le seuil
            }
            result.add(ArticleSousSeuilPoint.builder()
                    .articleId(asLong(r[0]))
                    .articleNom((String) r[1])
                    .stockTotal(stockTotal)
                    .seuilMin(seuilMin)
                    .manque(seuilMin - stockTotal)
                    .build());
        }
        // Tri par criticité : le plus gros manque en tête.
        result.sort((a, b) -> Long.compare(b.getManque(), a.getManque()));
        return result;
    }

    // =====================================================================
    //  Helpers.
    // =====================================================================

    /**
     * Entreprise de filtrage du contexte :
     * null -> pas de filtre (Swagger permissif) ; NO_BUSINESS_ACCESS (SUPER_ADMIN)
     * -> aucune entreprise ne correspond, donc résultats vides/zéro.
     */
    private Long filtre() {
        return currentUser.resolveBusinessFilterEntrepriseId();
    }

    private int normaliserFenetre(Integer jours) {
        if (jours == null) {
            return FENETRE_DEFAUT_JOURS;
        }
        return Math.min(FENETRE_MAX_JOURS, Math.max(FENETRE_MIN_JOURS, jours));
    }

    private int normaliserLimit(Integer limit) {
        if (limit == null) {
            return LIMIT_DEFAUT;
        }
        return Math.min(LIMIT_MAX, Math.max(LIMIT_MIN, limit));
    }

    private static long asLong(Object o) {
        return o == null ? 0L : ((Number) o).longValue();
    }

    private static int asInt(Object o) {
        return o == null ? 0 : ((Number) o).intValue();
    }

    private static BigDecimal asBigDecimal(Object o) {
        if (o == null) {
            return BigDecimal.ZERO;
        }
        if (o instanceof BigDecimal bd) {
            return bd;
        }
        return new BigDecimal(o.toString());
    }

    private static BigDecimal nz(BigDecimal v) {
        return v == null ? BigDecimal.ZERO : v;
    }
}
