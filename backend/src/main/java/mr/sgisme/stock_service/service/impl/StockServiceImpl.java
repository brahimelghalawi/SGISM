package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.StockRequest;
import mr.sgisme.stock_service.dto.StockResponse;
import mr.sgisme.stock_service.entity.Stock;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.StockMapper;
import mr.sgisme.stock_service.repository.StockRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.StockService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class StockServiceImpl implements StockService {

    private final StockRepository repository;
    private final StockMapper mapper;
    private final CurrentUserContext currentUser;

    @Override
    @Transactional(readOnly = true)
    public List<StockResponse> findAll() {
        Long entrepriseId = currentUser.resolveBusinessFilterEntrepriseId();
        List<Stock> stocks = (entrepriseId == null)
                ? repository.findAll()
                : repository.findByArticle_EntrepriseId(entrepriseId);
        return mapper.toResponseList(stocks);
    }

    @Override
    @Transactional(readOnly = true)
    public StockResponse findById(Long id) {
        return mapper.toResponse(get(id));
    }

    @Override
    public StockResponse create(StockRequest request) {
        return mapper.toResponse(repository.save(mapper.toEntity(request)));
    }

    @Override
    public StockResponse update(Long id, StockRequest request) {
        Stock entity = get(id);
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
     * Charge une ligne de stock en respectant l'isolation multi-entreprise. Le stock ne
     * porte pas d'entrepriseId propre : son entreprise est celle de son article. Un stock
     * rattaché à un article d'une autre entreprise est traité comme introuvable (404).
     */
    private Stock get(Long id) {
        Stock entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Stock introuvable : " + id));
        Long entrepriseId = (entity.getArticle() != null) ? entity.getArticle().getEntrepriseId() : null;
        if (currentUser.isForeignBusinessResource(entrepriseId)) {
            throw new ResourceNotFoundException("Stock introuvable : " + id);
        }
        return entity;
    }
}
