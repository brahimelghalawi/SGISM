package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.LigneInventaireRequest;
import mr.sgisme.stock_service.dto.LigneInventaireResponse;
import mr.sgisme.stock_service.entity.LigneInventaire;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.LigneInventaireMapper;
import mr.sgisme.stock_service.repository.LigneInventaireRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.LigneInventaireService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class LigneInventaireServiceImpl implements LigneInventaireService {

    private final LigneInventaireRepository repository;
    private final LigneInventaireMapper mapper;
    private final CurrentUserContext currentUser;

    @Override
    @Transactional(readOnly = true)
    public List<LigneInventaireResponse> findAll() {
        Long entrepriseId = currentUser.resolveBusinessFilterEntrepriseId();
        List<LigneInventaire> lignes = (entrepriseId == null)
                ? repository.findAll()
                : repository.findByEntrepriseId(entrepriseId);
        return mapper.toResponseList(lignes);
    }

    @Override
    @Transactional(readOnly = true)
    public LigneInventaireResponse findById(Long id) {
        return mapper.toResponse(get(id));
    }

    @Override
    public LigneInventaireResponse create(LigneInventaireRequest request) {
        LigneInventaire entity = mapper.toEntity(request);
        entity.setEntrepriseId(currentUser.resolveCreateEntrepriseId(request.getEntrepriseId()));
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public LigneInventaireResponse update(Long id, LigneInventaireRequest request) {
        LigneInventaire entity = get(id);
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
     * Charge une ligne d'inventaire en respectant l'isolation multi-entreprise : une ligne
     * d'une autre entreprise est traitée comme introuvable (404).
     */
    private LigneInventaire get(Long id) {
        LigneInventaire entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("LigneInventaire introuvable : " + id));
        if (currentUser.isForeignBusinessResource(entity.getEntrepriseId())) {
            throw new ResourceNotFoundException("LigneInventaire introuvable : " + id);
        }
        return entity;
    }
}
