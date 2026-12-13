package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.MouvementStockRequest;
import mr.sgisme.stock_service.dto.MouvementStockResponse;
import mr.sgisme.stock_service.entity.Entrepot;
import mr.sgisme.stock_service.entity.MouvementStock;
import mr.sgisme.stock_service.entity.Stock;
import mr.sgisme.stock_service.entity.Utilisateur;
import mr.sgisme.stock_service.enums.TypeMouvement;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.MouvementStockMapper;
import mr.sgisme.stock_service.repository.ArticleRepository;
import mr.sgisme.stock_service.repository.EntrepotRepository;
import mr.sgisme.stock_service.repository.MouvementStockRepository;
import mr.sgisme.stock_service.repository.StockRepository;
import mr.sgisme.stock_service.repository.UtilisateurRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.AlerteService;
import mr.sgisme.stock_service.service.MouvementStockService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;

@Service
@RequiredArgsConstructor
@Transactional
public class MouvementStockServiceImpl implements MouvementStockService {

    private final MouvementStockRepository repository;
    private final MouvementStockMapper mapper;
    private final CurrentUserContext currentUser;
    private final UtilisateurRepository utilisateurRepository;
    private final StockRepository stockRepository;
    private final ArticleRepository articleRepository;
    private final EntrepotRepository entrepotRepository;
    private final AlerteService alerteService;

    @Override
    @Transactional(readOnly = true)
    public List<MouvementStockResponse> findAll() {
        Long entrepriseId = currentUser.resolveBusinessFilterEntrepriseId();
        List<MouvementStock> mouvements = (entrepriseId == null)
                ? repository.findAll()
                : repository.findByEntrepriseId(entrepriseId);
        return mapper.toResponseList(mouvements);
    }

    @Override
    @Transactional(readOnly = true)
    public MouvementStockResponse findById(Long id) {
        return mapper.toResponse(get(id));
    }

    @Override
    public MouvementStockResponse create(MouvementStockRequest request) {
        MouvementStock entity = mapper.toEntity(request);
        entity.setEntrepriseId(currentUser.resolveCreateEntrepriseId(request.getEntrepriseId()));
        entity.setUtilisateur(resolveUtilisateur(request.getUtilisateurId()));
        // Entrepôt de destination conservé sur l'historique (TRANSFERT uniquement).
        entity.setEntrepotDestination(resolveEntrepotDestination(request));
        if (entity.getDateMouvement() == null) {
            entity.setDateMouvement(LocalDateTime.now());
        }
        // Numéro de référence lisible et unique par entreprise (MVT-{année}-{séquence}),
        // généré automatiquement à la création.
        entity.setReference(generateReference(entity.getEntrepriseId(), entity.getDateMouvement()));
        // Le mouvement met à jour la quantité en stock de l'entrepôt concerné.
        // En cas d'effet invalide (ex. transfert incohérent), une exception est
        // levée AVANT la sauvegarde : la transaction est annulée (atomique).
        applyStockEffect(request);
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public MouvementStockResponse update(Long id, MouvementStockRequest request) {
        MouvementStock entity = get(id);
        mapper.update(request, entity);
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public void delete(Long id) {
        // Isolation multi-entreprise : 404 si absent OU appartenant à une autre entreprise.
        get(id);
        repository.deleteById(id);
    }

    /**
     * Rattache le mouvement à l'utilisateur connecté (déduit du token), sinon à
     * l'utilisateur fourni dans la requête (cas permissif Swagger). Renvoie une
     * référence MANAGÉE (getReferenceById) pour éviter le TransientObjectException,
     * ou {@code null} si aucun utilisateur valide n'est disponible.
     */
    private Utilisateur resolveUtilisateur(Long requestedUtilisateurId) {
        Long userId = currentUser.getUserId();
        if (userId == null) {
            userId = requestedUtilisateurId;
        }
        if (userId == null || !utilisateurRepository.existsById(userId)) {
            return null;
        }
        return utilisateurRepository.getReferenceById(userId);
    }

    /**
     * Si le mouvement est un TRANSFERT avec un entrepôt de destination valide,
     * renvoie une référence managée vers cet entrepôt (pour la persistance de
     * l'historique). Sinon {@code null}. La validation métier complète (destination
     * non nulle, différente de la source, même entreprise) est faite dans
     * {@link #applyTransfert(MouvementStockRequest)}.
     */
    private Entrepot resolveEntrepotDestination(MouvementStockRequest request) {
        if (request.getType() != TypeMouvement.TRANSFERT
                || request.getEntrepotDestinationId() == null
                || !entrepotRepository.existsById(request.getEntrepotDestinationId())) {
            return null;
        }
        return entrepotRepository.getReferenceById(request.getEntrepotDestinationId());
    }

    /**
     * Répercute le mouvement sur le stock par couple (article, entrepôt) :
     * <ul>
     *   <li>ENTREE    : crée la ligne de stock si absente, puis ajoute la quantité ;</li>
     *   <li>SORTIE    : retire la quantité (refus si stock insuffisant) ;</li>
     *   <li>TRANSFERT : débite l'entrepôt source et crédite l'entrepôt destination
     *       de la même quantité (atomique) — cf. {@link #applyTransfert} ;</li>
     *   <li>AJUSTEMENT: fixe le stock de l'entrepôt source à la valeur absolue
     *       {@code quantite} — cf. {@link #applyAjustement}.</li>
     * </ul>
     * Après toute variation effective, réévalue l'alerte de seuil de l'article
     * ({@link AlerteService#evaluerAlerte(mr.sgisme.stock_service.entity.Article)})
     * dans la même transaction que le mouvement.
     */
    private void applyStockEffect(MouvementStockRequest request) {
        TypeMouvement type = request.getType();
        Long articleId = request.getArticleId();
        Long entrepotId = request.getEntrepotId();
        int quantite = request.getQuantite();
        if (type == null || articleId == null || entrepotId == null) {
            return;
        }
        switch (type) {
            case ENTREE -> {
                if (quantite <= 0) {
                    return;
                }
                addToStock(articleId, entrepotId, quantite);
            }
            case SORTIE -> {
                if (quantite <= 0) {
                    return;
                }
                removeFromStock(articleId, entrepotId, quantite);
            }
            case TRANSFERT -> applyTransfert(request);
            case AJUSTEMENT -> applyAjustement(articleId, entrepotId, quantite);
        }
        // Le stock de l'article a (potentiellement) varié : (re)génère ou résout
        // l'alerte de seuil automatiquement. Pour un TRANSFERT le total inter-entrepôts
        // est conservé, mais on réévalue par cohérence.
        articleRepository.findById(articleId).ifPresent(alerteService::evaluerAlerte);
    }

    /** Ajoute {@code quantite} au stock (article, entrepôt), créant la ligne si absente. */
    private void addToStock(Long articleId, Long entrepotId, int quantite) {
        Stock stock = stockRepository.findByArticleIdAndEntrepotId(articleId, entrepotId)
                .orElseGet(() -> Stock.builder()
                        .article(articleRepository.getReferenceById(articleId))
                        .entrepot(entrepotRepository.getReferenceById(entrepotId))
                        .quantite(0)
                        .build());
        stock.setQuantite(stock.getQuantite() + quantite);
        stockRepository.save(stock);
    }

    /** Retire {@code quantite} du stock (article, entrepôt) ; refuse si insuffisant. */
    private void removeFromStock(Long articleId, Long entrepotId, int quantite) {
        Stock stock = stockRepository.findByArticleIdAndEntrepotId(articleId, entrepotId)
                .orElseThrow(() -> new IllegalArgumentException(
                        "Aucun stock pour cet article dans cet entrepôt : opération impossible."));
        int nouvelleQuantite = stock.getQuantite() - quantite;
        if (nouvelleQuantite < 0) {
            throw new IllegalArgumentException(
                    "Stock insuffisant : disponible " + stock.getQuantite()
                            + ", demandé " + quantite + ".");
        }
        stock.setQuantite(nouvelleQuantite);
        stockRepository.save(stock);
    }

    /**
     * TRANSFERT : déplace {@code quantite} de l'entrepôt source vers l'entrepôt
     * destination (même entreprise). Toutes les vérifications sont faites avant la
     * moindre écriture, et débit/crédit ont lieu dans la même transaction (atomique).
     */
    private void applyTransfert(MouvementStockRequest request) {
        Long articleId = request.getArticleId();
        Long sourceId = request.getEntrepotId();
        Long destinationId = request.getEntrepotDestinationId();
        int quantite = request.getQuantite();

        if (quantite <= 0) {
            throw new IllegalArgumentException(
                    "La quantité d'un transfert doit être strictement positive.");
        }
        if (destinationId == null) {
            throw new IllegalArgumentException(
                    "Un transfert exige un entrepôt de destination (entrepotDestinationId).");
        }
        if (destinationId.equals(sourceId)) {
            throw new IllegalArgumentException(
                    "L'entrepôt de destination doit être différent de l'entrepôt source.");
        }
        Entrepot source = entrepotRepository.findById(sourceId)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Entrepôt source introuvable : " + sourceId));
        Entrepot destination = entrepotRepository.findById(destinationId)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Entrepôt destination introuvable : " + destinationId));
        if (!Objects.equals(source.getEntrepriseId(), destination.getEntrepriseId())) {
            throw new IllegalArgumentException(
                    "Le transfert doit se faire entre entrepôts de la même entreprise.");
        }

        // Débit source (contrôle de stock suffisant) puis crédit destination.
        removeFromStock(articleId, sourceId, quantite);
        addToStock(articleId, destinationId, quantite);
    }

    /**
     * AJUSTEMENT : fixe le stock (article, entrepôt source) à la valeur ABSOLUE
     * {@code quantite} (et non un delta). Crée la ligne si absente ; refuse une
     * valeur négative.
     */
    private void applyAjustement(Long articleId, Long entrepotId, int quantite) {
        if (quantite < 0) {
            throw new IllegalArgumentException(
                    "La quantité d'un ajustement ne peut pas être négative.");
        }
        Stock stock = stockRepository.findByArticleIdAndEntrepotId(articleId, entrepotId)
                .orElseGet(() -> Stock.builder()
                        .article(articleRepository.getReferenceById(articleId))
                        .entrepot(entrepotRepository.getReferenceById(entrepotId))
                        .quantite(0)
                        .build());
        stock.setQuantite(quantite);
        stockRepository.save(stock);
    }

    /**
     * Génère le numéro de référence d'un mouvement au format
     * {@code MVT-{année}-{séquence}} (séquence sur 4 chiffres, ex. MVT-2026-0001).
     * La séquence est calculée par {@code max+1} sur les références existantes de
     * la même entreprise et de la même année (concurrence gérée simplement, comme
     * demandé). L'année provient de la date du mouvement.
     */
    private String generateReference(Long entrepriseId, LocalDateTime dateMouvement) {
        int year = (dateMouvement != null ? dateMouvement : LocalDateTime.now()).getYear();
        String prefix = "MVT-" + year + "-";
        String max = repository.findMaxReference(entrepriseId, prefix);
        int next = 1;
        if (max != null && max.length() > prefix.length()) {
            try {
                next = Integer.parseInt(max.substring(prefix.length())) + 1;
            } catch (NumberFormatException ignored) {
                // Référence existante au format inattendu : on repart à 1 par sécurité.
            }
        }
        return prefix + String.format("%04d", next);
    }

    /**
     * Charge un mouvement en respectant l'isolation multi-entreprise : un mouvement d'une
     * autre entreprise est traité comme introuvable (404).
     */
    private MouvementStock get(Long id) {
        MouvementStock entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("MouvementStock introuvable : " + id));
        if (currentUser.isForeignBusinessResource(entity.getEntrepriseId())) {
            throw new ResourceNotFoundException("MouvementStock introuvable : " + id);
        }
        return entity;
    }
}
