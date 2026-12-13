package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.ArticleRequest;
import mr.sgisme.stock_service.dto.ArticleResponse;
import mr.sgisme.stock_service.entity.Article;
import mr.sgisme.stock_service.entity.Stock;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.ArticleMapper;
import mr.sgisme.stock_service.entity.Categorie;
import mr.sgisme.stock_service.repository.AlerteRepository;
import mr.sgisme.stock_service.repository.ArticleRepository;
import mr.sgisme.stock_service.repository.CategorieRepository;
import mr.sgisme.stock_service.repository.EntrepotRepository;
import mr.sgisme.stock_service.repository.MouvementStockRepository;
import mr.sgisme.stock_service.repository.StockRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.ArticleService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class ArticleServiceImpl implements ArticleService {

    private final ArticleRepository repository;
    private final ArticleMapper mapper;
    private final CurrentUserContext currentUser;
    private final StockRepository stockRepository;
    private final EntrepotRepository entrepotRepository;
    private final CategorieRepository categorieRepository;
    private final MouvementStockRepository mouvementStockRepository;
    private final AlerteRepository alerteRepository;

    @Override
    @Transactional(readOnly = true)
    public List<ArticleResponse> findAll() {
        Long entrepriseId = currentUser.resolveBusinessFilterEntrepriseId();
        List<Article> articles = (entrepriseId == null)
                ? repository.findAll()
                : repository.findByEntrepriseId(entrepriseId);
        return mapper.toResponseList(articles);
    }

    @Override
    @Transactional(readOnly = true)
    public ArticleResponse findById(Long id) {
        return mapper.toResponse(get(id));
    }

    @Override
    public ArticleResponse create(ArticleRequest request) {
        Article entity = mapper.toEntity(request);
        entity.setEntrepriseId(currentUser.resolveCreateEntrepriseId(request.getEntrepriseId()));
        entity.setCategorie(resolveCategorie(request.getCategorieId()));
        // Un article DOIT être rattaché à un entrepôt dès sa création : l'entrepôt
        // est donc obligatoire. On refuse (400) toute création sans entrepôt.
        Long entrepotId = request.getEntrepotId();
        if (entrepotId == null) {
            throw new IllegalArgumentException(
                    "L'entrepôt est obligatoire à la création d'un article.");
        }
        if (!entrepotRepository.existsById(entrepotId)) {
            throw new IllegalArgumentException("Entrepôt introuvable : " + entrepotId);
        }

        Article saved = repository.save(entity);

        // On crée systématiquement la ligne de stock (article, entrepôt) — même
        // avec une quantité 0 — pour que l'article ne soit jamais "flottant".
        stockRepository.save(Stock.builder()
                .article(saved)
                .entrepot(entrepotRepository.getReferenceById(entrepotId))
                .quantite(Math.max(0, request.getQuantiteInitiale()))
                .build());
        return mapper.toResponse(saved);
    }

    @Override
    public ArticleResponse update(Long id, ArticleRequest request) {
        Article entity = get(id);
        mapper.update(request, entity);
        entity.setCategorie(resolveCategorie(request.getCategorieId()));
        return mapper.toResponse(repository.save(entity));
    }

    /** Référence managée de catégorie (ou null), pour éviter une instance transient. */
    private Categorie resolveCategorie(Long categorieId) {
        if (categorieId == null || !categorieRepository.existsById(categorieId)) {
            return null;
        }
        return categorieRepository.getReferenceById(categorieId);
    }

    @Override
    public void delete(Long id) {
        // Isolation multi-entreprise : 404 si l'article est absent OU appartient à une autre entreprise.
        get(id);
        // On supprime d'abord les données liées (stocks, mouvements, alertes) qui
        // référencent l'article, sinon la contrainte de clé étrangère bloque la suppression.
        alerteRepository.deleteByArticleId(id);
        mouvementStockRepository.deleteByArticleId(id);
        stockRepository.deleteByArticleId(id);
        repository.deleteById(id);
    }

    /**
     * Charge un article en respectant l'isolation multi-entreprise : un article d'une
     * autre entreprise (ou tout article pour le SUPER_ADMIN, sans accès métier) est
     * traité comme introuvable (404) plutôt que révélé.
     */
    private Article get(Long id) {
        Article entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Article introuvable : " + id));
        if (currentUser.isForeignBusinessResource(entity.getEntrepriseId())) {
            throw new ResourceNotFoundException("Article introuvable : " + id);
        }
        return entity;
    }
}
