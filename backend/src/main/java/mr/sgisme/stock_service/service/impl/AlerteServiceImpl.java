package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import mr.sgisme.stock_service.dto.AlerteRequest;
import mr.sgisme.stock_service.dto.AlerteResponse;
import mr.sgisme.stock_service.entity.Alerte;
import mr.sgisme.stock_service.entity.Article;
import mr.sgisme.stock_service.enums.StatutAlerte;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.AlerteMapper;
import mr.sgisme.stock_service.repository.AlerteRepository;
import mr.sgisme.stock_service.repository.StockRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.AlerteService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Transactional
@Slf4j
public class AlerteServiceImpl implements AlerteService {

    /** Type d'alerte généré automatiquement quand le stock atteint/passe sous le seuil. */
    public static final String TYPE_SEUIL_MIN = "SEUIL_MIN";

    private final AlerteRepository repository;
    private final AlerteMapper mapper;
    private final CurrentUserContext currentUser;
    private final StockRepository stockRepository;

    @Override
    @Transactional(readOnly = true)
    public List<AlerteResponse> findAll() {
        Long entrepriseId = currentUser.resolveBusinessFilterEntrepriseId();
        List<Alerte> alertes = (entrepriseId == null)
                ? repository.findAll()
                : repository.findByEntrepriseId(entrepriseId);
        return mapper.toResponseList(alertes);
    }

    @Override
    @Transactional(readOnly = true)
    public AlerteResponse findById(Long id) {
        return mapper.toResponse(get(id));
    }

    @Override
    public AlerteResponse create(AlerteRequest request) {
        Alerte entity = mapper.toEntity(request);
        entity.setEntrepriseId(currentUser.resolveCreateEntrepriseId(request.getEntrepriseId()));
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(LocalDateTime.now());
        }
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public AlerteResponse update(Long id, AlerteRequest request) {
        Alerte entity = get(id);
        mapper.update(request, entity);
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public void delete(Long id) {
        // Isolation multi-entreprise : 404 si absente OU appartenant à une autre entreprise.
        get(id);
        repository.deleteById(id);
    }

    @Override
    public AlerteResponse marquerCommeLue(Long id) {
        Alerte entity = get(id);
        entity.setStatut(StatutAlerte.LUE);
        return mapper.toResponse(repository.save(entity));
    }

    /**
     * Cœur de la génération automatique des alertes de seuil. Appelée après chaque
     * mouvement modifiant le stock (et au seed) ; s'exécute dans la transaction
     * appelante pour rester cohérente avec le mouvement.
     */
    @Override
    public void evaluerAlerte(Article article) {
        if (article == null || article.getId() == null) {
            return;
        }
        int stockTotal = stockRepository.sumQuantiteByArticleId(article.getId());
        int seuil = article.getSeuilMin();
        Optional<Alerte> existante =
                repository.findFirstByArticleIdAndStatut(article.getId(), StatutAlerte.NON_LUE);

        if (stockTotal <= seuil) {
            String message = String.format(
                    "Seuil minimum atteint pour l'article %s (réf. %s) : stock total %d <= seuil %d.",
                    article.getDesignation(), article.getReference(), stockTotal, seuil);
            if (existante.isPresent()) {
                // Une alerte NON_LUE existe déjà -> pas de doublon, on rafraîchit juste le message.
                Alerte a = existante.get();
                a.setMessage(message);
                repository.save(a);
            } else {
                Alerte a = Alerte.builder()
                        .type(TYPE_SEUIL_MIN)
                        .message(message)
                        .dateCreation(LocalDateTime.now())
                        .statut(StatutAlerte.NON_LUE)
                        .article(article)
                        .entrepriseId(article.getEntrepriseId())
                        .build();
                repository.save(a);
                log.info("[ALERTE] Seuil min déclenché pour article id={} ({}) : stock {} <= seuil {}.",
                        article.getId(), article.getReference(), stockTotal, seuil);
            }
        } else if (existante.isPresent()) {
            // Le stock est repassé au-dessus du seuil -> on résout l'alerte (résolution auto).
            Alerte a = existante.get();
            a.setStatut(StatutAlerte.LUE);
            repository.save(a);
            log.info("[ALERTE] Seuil min résolu pour article id={} ({}) : stock {} > seuil {}.",
                    article.getId(), article.getReference(), stockTotal, seuil);
        }
    }

    /**
     * Charge une alerte en respectant l'isolation multi-entreprise : une alerte d'une
     * autre entreprise est traitée comme introuvable (404). Utilisé par findById, update,
     * delete et marquerCommeLue.
     */
    private Alerte get(Long id) {
        Alerte entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Alerte introuvable : " + id));
        if (currentUser.isForeignBusinessResource(entity.getEntrepriseId())) {
            throw new ResourceNotFoundException("Alerte introuvable : " + id);
        }
        return entity;
    }
}
