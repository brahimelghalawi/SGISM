package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.EntrepotRequest;
import mr.sgisme.stock_service.dto.EntrepotResponse;
import mr.sgisme.stock_service.entity.Entrepot;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.EntrepotMapper;
import mr.sgisme.stock_service.repository.EntrepotRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.EntrepotService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class EntrepotServiceImpl implements EntrepotService {

    private final EntrepotRepository repository;
    private final EntrepotMapper mapper;
    private final CurrentUserContext currentUser;

    @Override
    @Transactional(readOnly = true)
    public List<EntrepotResponse> findAll() {
        Long entrepriseId = currentUser.resolveBusinessFilterEntrepriseId();
        List<Entrepot> entrepots = (entrepriseId == null)
                ? repository.findAll()
                : repository.findByEntrepriseId(entrepriseId);
        return mapper.toResponseList(entrepots);
    }

    @Override
    @Transactional(readOnly = true)
    public EntrepotResponse findById(Long id) {
        return mapper.toResponse(get(id));
    }

    @Override
    public EntrepotResponse create(EntrepotRequest request) {
        Entrepot entity = mapper.toEntity(request);
        entity.setEntrepriseId(currentUser.resolveCreateEntrepriseId(request.getEntrepriseId()));
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public EntrepotResponse update(Long id, EntrepotRequest request) {
        Entrepot entity = get(id);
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
     * Charge un entrepôt en respectant l'isolation multi-entreprise : un entrepôt d'une
     * autre entreprise est traité comme introuvable (404).
     */
    private Entrepot get(Long id) {
        Entrepot entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Entrepot introuvable : " + id));
        if (currentUser.isForeignBusinessResource(entity.getEntrepriseId())) {
            throw new ResourceNotFoundException("Entrepot introuvable : " + id);
        }
        return entity;
    }
}
