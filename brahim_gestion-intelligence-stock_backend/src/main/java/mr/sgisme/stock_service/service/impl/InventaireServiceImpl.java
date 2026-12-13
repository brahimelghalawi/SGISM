package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.AjoutLigneRequest;
import mr.sgisme.stock_service.dto.ClotureInventaireResponse;
import mr.sgisme.stock_service.dto.DemarrerInventaireRequest;
import mr.sgisme.stock_service.dto.InventaireRequest;
import mr.sgisme.stock_service.dto.InventaireResponse;
import mr.sgisme.stock_service.dto.LigneInventaireResponse;
import mr.sgisme.stock_service.dto.MouvementStockRequest;
import mr.sgisme.stock_service.dto.SaisieLigneRequest;
import mr.sgisme.stock_service.entity.Entrepot;
import mr.sgisme.stock_service.entity.Inventaire;
import mr.sgisme.stock_service.entity.LigneInventaire;
import mr.sgisme.stock_service.entity.Stock;
import mr.sgisme.stock_service.entity.Utilisateur;
import mr.sgisme.stock_service.enums.StatutInventaire;
import mr.sgisme.stock_service.enums.TypeMouvement;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.InventaireMapper;
import mr.sgisme.stock_service.mapper.LigneInventaireMapper;
import mr.sgisme.stock_service.repository.ArticleRepository;
import mr.sgisme.stock_service.repository.EntrepotRepository;
import mr.sgisme.stock_service.repository.InventaireRepository;
import mr.sgisme.stock_service.repository.LigneInventaireRepository;
import mr.sgisme.stock_service.repository.StockRepository;
import mr.sgisme.stock_service.repository.UtilisateurRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.InventaireService;
import mr.sgisme.stock_service.service.MouvementStockService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.Objects;

@Service
@RequiredArgsConstructor
@Transactional
public class InventaireServiceImpl implements InventaireService {

    private final InventaireRepository repository;
    private final InventaireMapper mapper;
    private final CurrentUserContext currentUser;
    private final LigneInventaireRepository ligneRepository;
    private final LigneInventaireMapper ligneMapper;
    private final StockRepository stockRepository;
    private final ArticleRepository articleRepository;
    private final EntrepotRepository entrepotRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final MouvementStockService mouvementStockService;

    @Override
    @Transactional(readOnly = true)
    public List<InventaireResponse> findAll() {
        Long entrepriseId = currentUser.resolveBusinessFilterEntrepriseId();
        List<Inventaire> inventaires = (entrepriseId == null)
                ? repository.findAll()
                : repository.findByEntrepriseId(entrepriseId);
        return mapper.toResponseList(inventaires);
    }

    @Override
    @Transactional(readOnly = true)
    public InventaireResponse findById(Long id) {
        return toResponseWithLignes(getScoped(id));
    }

    @Override
    public InventaireResponse create(InventaireRequest request) {
        Inventaire entity = mapper.toEntity(request);
        entity.setEntrepriseId(currentUser.resolveCreateEntrepriseId(request.getEntrepriseId()));
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public InventaireResponse update(Long id, InventaireRequest request) {
        Inventaire entity = getScoped(id);
        mapper.update(request, entity);
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public void delete(Long id) {
        Inventaire entity = getScoped(id);
        repository.delete(entity);
    }

    // ------------------------------------------------------------------
    // Logique métier de l'inventaire
    // ------------------------------------------------------------------

    @Override
    public InventaireResponse demarrer(DemarrerInventaireRequest request) {
        Long entrepriseId = currentUser.resolveCreateEntrepriseId(request.getEntrepriseId());

        Entrepot entrepot = entrepotRepository.findById(request.getEntrepotId())
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Entrepôt introuvable : " + request.getEntrepotId()));

        // Isolation multi-entreprise : un non SUPER_ADMIN ne peut inventorier que ses entrepôts.
        if (entrepriseId != null && !Objects.equals(entrepot.getEntrepriseId(), entrepriseId)) {
            throw new IllegalArgumentException(
                    "L'entrepôt n'appartient pas à votre entreprise : inventaire impossible.");
        }

        Inventaire inventaire = Inventaire.builder()
                .dateInventaire(LocalDate.now())
                .statut(StatutInventaire.EN_COURS)
                .entrepot(entrepot)
                .utilisateur(resolveUtilisateur())
                .entrepriseId(entrepriseId)
                .build();
        inventaire = repository.save(inventaire);

        // Pré-remplit une ligne par article ayant du stock dans cet entrepôt :
        // quantiteTheorique = stock actuel, quantitePhysique/ecart = null (non compté).
        List<Stock> stocks = stockRepository.findByEntrepotId(entrepot.getId());
        Inventaire finalInventaire = inventaire;
        Long ligneEntreprise = (entrepriseId != null) ? entrepriseId : entrepot.getEntrepriseId();
        List<LigneInventaire> lignes = stocks.stream()
                .map(stock -> LigneInventaire.builder()
                        .inventaire(finalInventaire)
                        .article(stock.getArticle())
                        .quantiteTheorique(stock.getQuantite())
                        .quantitePhysique(null)
                        .ecart(null)
                        .entrepriseId(ligneEntreprise)
                        .build())
                .toList();
        ligneRepository.saveAll(lignes);

        return toResponseWithLignes(inventaire);
    }

    @Override
    public LigneInventaireResponse saisirLigne(Long inventaireId, Long ligneId, SaisieLigneRequest request) {
        Inventaire inventaire = getScoped(inventaireId);
        assertEnCours(inventaire);

        LigneInventaire ligne = getLigne(ligneId);
        if (!Objects.equals(ligne.getInventaire().getId(), inventaireId)) {
            throw new IllegalArgumentException(
                    "La ligne " + ligneId + " n'appartient pas à l'inventaire " + inventaireId + ".");
        }

        int physique = request.getQuantitePhysique();
        ligne.setQuantitePhysique(physique);
        ligne.setEcart(physique - ligne.getQuantiteTheorique());
        return ligneMapper.toResponse(ligneRepository.save(ligne));
    }

    @Override
    public LigneInventaireResponse ajouterLigne(Long inventaireId, AjoutLigneRequest request) {
        Inventaire inventaire = getScoped(inventaireId);
        assertEnCours(inventaire);

        if (!articleRepository.existsById(request.getArticleId())) {
            throw new ResourceNotFoundException("Article introuvable : " + request.getArticleId());
        }
        ligneRepository.findByInventaireIdAndArticleId(inventaireId, request.getArticleId())
                .ifPresent(l -> {
                    throw new IllegalArgumentException(
                            "Une ligne existe déjà pour cet article dans cet inventaire (id=" + l.getId() + ").");
                });

        int physique = request.getQuantitePhysique();
        LigneInventaire ligne = LigneInventaire.builder()
                .inventaire(inventaire)
                .article(articleRepository.getReferenceById(request.getArticleId()))
                .quantiteTheorique(0)
                .quantitePhysique(physique)
                .ecart(physique) // ecart = physique - 0
                .entrepriseId(inventaire.getEntrepriseId())
                .build();
        return ligneMapper.toResponse(ligneRepository.save(ligne));
    }

    @Override
    public ClotureInventaireResponse cloturer(Long id) {
        Inventaire inventaire = getScoped(id);
        assertEnCours(inventaire);

        Long entrepotId = inventaire.getEntrepot().getId();
        List<LigneInventaire> lignes = ligneRepository.findByInventaireId(id);

        int nombreComptees = 0;
        int nombreAjustements = 0;
        for (LigneInventaire ligne : lignes) {
            if (ligne.getQuantitePhysique() == null) {
                continue; // non comptée -> ignorée
            }
            nombreComptees++;
            if (ligne.getEcart() == null || ligne.getEcart() == 0) {
                continue; // pas d'écart -> aucun ajustement
            }
            // Ajustement : fixe le stock (article, entrepôt) à la quantité physique constatée.
            // On réutilise la logique d'ajustement existante (MouvementStock AJUSTEMENT), qui
            // pose le stock à la valeur absolue ET déclenche evaluerAlerte(article) — le tout
            // dans la transaction de clôture.
            MouvementStockRequest mvt = new MouvementStockRequest();
            mvt.setType(TypeMouvement.AJUSTEMENT);
            mvt.setQuantite(ligne.getQuantitePhysique());
            mvt.setArticleId(ligne.getArticle().getId());
            mvt.setEntrepotId(entrepotId);
            mvt.setMotif("Ajustement inventaire #" + id);
            mvt.setEntrepriseId(inventaire.getEntrepriseId());
            mouvementStockService.create(mvt);
            nombreAjustements++;
        }

        inventaire.setStatut(StatutInventaire.CLOTURE);
        repository.save(inventaire);

        return ClotureInventaireResponse.builder()
                .inventaireId(id)
                .statut(StatutInventaire.CLOTURE)
                .nombreLignes(lignes.size())
                .nombreLignesComptees(nombreComptees)
                .nombreEcarts(nombreAjustements)
                .nombreAjustements(nombreAjustements)
                .build();
    }

    // ------------------------------------------------------------------
    // Helpers
    // ------------------------------------------------------------------

    private InventaireResponse toResponseWithLignes(Inventaire inventaire) {
        InventaireResponse response = mapper.toResponse(inventaire);
        response.setLignes(ligneMapper.toResponseList(
                ligneRepository.findByInventaireId(inventaire.getId())));
        return response;
    }

    private void assertEnCours(Inventaire inventaire) {
        if (inventaire.getStatut() != StatutInventaire.EN_COURS) {
            throw new IllegalArgumentException(
                    "Opération impossible : l'inventaire " + inventaire.getId()
                            + " n'est pas EN_COURS (statut actuel : " + inventaire.getStatut() + ").");
        }
    }

    /**
     * Rattache l'inventaire à l'utilisateur connecté (déduit du token), via une
     * référence managée pour éviter le TransientObjectException, ou {@code null}
     * si aucun utilisateur n'est disponible (cas permissif Swagger).
     */
    private Utilisateur resolveUtilisateur() {
        Long userId = currentUser.getUserId();
        if (userId == null || !utilisateurRepository.existsById(userId)) {
            return null;
        }
        return utilisateurRepository.getReferenceById(userId);
    }

    /**
     * Charge un inventaire en respectant l'isolation multi-entreprise : si un filtre
     * d'entreprise s'applique (non SUPER_ADMIN, token présent), l'inventaire d'une
     * autre entreprise est traité comme introuvable.
     */
    private Inventaire getScoped(Long id) {
        Inventaire inventaire = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Inventaire introuvable : " + id));
        if (currentUser.isForeignBusinessResource(inventaire.getEntrepriseId())) {
            throw new ResourceNotFoundException("Inventaire introuvable : " + id);
        }
        return inventaire;
    }

    private LigneInventaire getLigne(Long id) {
        return ligneRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("LigneInventaire introuvable : " + id));
    }
}
