package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.CategorieRequest;
import mr.sgisme.stock_service.dto.CategorieResponse;
import mr.sgisme.stock_service.entity.Categorie;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.CategorieMapper;
import mr.sgisme.stock_service.repository.CategorieRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.CategorieService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class CategorieServiceImpl implements CategorieService {

    private final CategorieRepository repository;
    private final CategorieMapper mapper;
    private final CurrentUserContext currentUser;

    @Override
    @Transactional(readOnly = true)
    public List<CategorieResponse> findAll() {
        Long entrepriseId = currentUser.resolveBusinessFilterEntrepriseId();
        List<Categorie> categories = (entrepriseId == null)
                ? repository.findAll()
                : repository.findByEntrepriseId(entrepriseId);
        return mapper.toResponseList(categories);
    }

    @Override
    @Transactional(readOnly = true)
    public CategorieResponse findById(Long id) {
        return mapper.toResponse(get(id));
    }

    @Override
    public CategorieResponse create(CategorieRequest request) {
        Categorie entity = mapper.toEntity(request);
        entity.setEntrepriseId(currentUser.resolveCreateEntrepriseId(request.getEntrepriseId()));
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public CategorieResponse update(Long id, CategorieRequest request) {
        Categorie entity = get(id);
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
     * Charge une catégorie en respectant l'isolation multi-entreprise : une catégorie
     * d'une autre entreprise est traitée comme introuvable (404).
     */
    private Categorie get(Long id) {
        Categorie entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Categorie introuvable : " + id));
        if (currentUser.isForeignBusinessResource(entity.getEntrepriseId())) {
            throw new ResourceNotFoundException("Categorie introuvable : " + id);
        }
        return entity;
    }
}
