package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.UtilisateurRequest;
import mr.sgisme.stock_service.dto.UtilisateurResponse;
import mr.sgisme.stock_service.entity.Utilisateur;
import mr.sgisme.stock_service.enums.Role;
import mr.sgisme.stock_service.exception.ConflictException;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.UtilisateurMapper;
import mr.sgisme.stock_service.repository.InventaireRepository;
import mr.sgisme.stock_service.repository.MouvementStockRepository;
import mr.sgisme.stock_service.repository.UtilisateurRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.UtilisateurService;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class UtilisateurServiceImpl implements UtilisateurService {

    private final UtilisateurRepository repository;
    private final UtilisateurMapper mapper;
    private final CurrentUserContext currentUser;
    private final PasswordEncoder passwordEncoder;
    private final MouvementStockRepository mouvementStockRepository;
    private final InventaireRepository inventaireRepository;

    @Override
    @Transactional(readOnly = true)
    public List<UtilisateurResponse> findAll() {
        // Cloisonnement strict de la liste des utilisateurs (source de vérité côté serveur) :
        //  - SUPER_ADMIN (administrateur plateforme) : ne voit QUE les comptes ADMIN des
        //    entreprises. Les rôles internes (gestionnaire/magasinier/décideur) sont des
        //    données privées des entreprises et ne doivent jamais remonter.
        //  - ADMIN / autres rôles authentifiés : uniquement les utilisateurs de LEUR entreprise.
        //  - Appel sans token (Swagger, permissif) : tous les utilisateurs.
        if (currentUser.isAuthenticated() && currentUser.isSuperAdmin()) {
            return mapper.toResponseList(repository.findByRole(Role.ADMIN));
        }
        Long entrepriseId = currentUser.resolveFilterEntrepriseId();
        List<Utilisateur> users = (entrepriseId == null)
                ? repository.findAll()
                : repository.findByEntrepriseId(entrepriseId);
        return mapper.toResponseList(users);
    }

    @Override
    @Transactional(readOnly = true)
    public UtilisateurResponse findById(Long id) {
        return mapper.toResponse(get(id));
    }

    @Override
    public UtilisateurResponse create(UtilisateurRequest request) {
        // Application de la matrice de création de comptes :
        //  - SUPER_ADMIN (administrateur plateforme) ne crée QUE des comptes ADMIN
        //    (rattachés à une entreprise existante) ;
        //  - ADMIN (ou tout autre rôle métier) crée les rôles de SON entreprise
        //    (GESTIONNAIRE / MAGASINIER / DECIDEUR / ADMIN) mais JAMAIS de SUPER_ADMIN.
        // L'entreprise est de toute façon forcée plus bas via resolveCreateEntrepriseId.
        if (currentUser.isAuthenticated()) {
            if (currentUser.isSuperAdmin()) {
                if (request.getRole() != Role.ADMIN) {
                    throw new IllegalArgumentException(
                            "Un super administrateur ne peut créer que des comptes ADMIN.");
                }
            } else if (request.getRole() == Role.SUPER_ADMIN) {
                throw new IllegalArgumentException(
                        "Vous n'êtes pas autorisé à créer un super administrateur.");
            }
        }
        Utilisateur entity = mapper.toEntity(request);
        // Mot de passe toujours stocké hashé (BCrypt).
        entity.setMotDePasse(encodeOrNull(request.getMotDePasse()));
        // L'entreprise est forcée pour les rôles non super-admin.
        entity.setEntrepriseId(currentUser.resolveCreateEntrepriseId(request.getEntrepriseId()));
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public UtilisateurResponse update(Long id, UtilisateurRequest request) {
        Utilisateur entity = get(id);
        String existingHash = entity.getMotDePasse();
        mapper.update(request, entity);
        // Si un nouveau mot de passe est fourni -> on le hashe, sinon on garde l'ancien.
        if (request.getMotDePasse() != null && !request.getMotDePasse().isBlank()) {
            entity.setMotDePasse(passwordEncoder.encode(request.getMotDePasse()));
        } else {
            entity.setMotDePasse(existingHash);
        }
        // Un non super-admin ne peut pas déplacer un utilisateur hors de son entreprise.
        if (currentUser.isAuthenticated() && !currentUser.isSuperAdmin()) {
            entity.setEntrepriseId(currentUser.getEntrepriseId());
        }
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public void delete(Long id) {
        // Isolation : un ADMIN ne supprime que les users de SON entreprise ; le SUPER_ADMIN
        // uniquement des comptes ADMIN. Tout autre cas -> 404 (cf. get).
        Utilisateur user = get(id);

        // Garde-fou 1 : un utilisateur référencé par un historique (mouvements de
        // stock ou inventaires) ne peut pas être supprimé sans casser la traçabilité.
        // On REFUSE proprement avec un code métier (409) -> message localisé côté client.
        if (mouvementStockRepository.existsByUtilisateurId(id)
                || inventaireRepository.existsByUtilisateurId(id)) {
            throw new ConflictException("USER_HAS_HISTORY",
                    "Impossible de supprimer : cet utilisateur a un historique de mouvements ou d'inventaires.");
        }

        // Garde-fou 2 : on ne supprime jamais le DERNIER compte ADMIN d'une entreprise
        // (sinon l'entreprise n'aurait plus d'administrateur).
        if (user.getRole() == Role.ADMIN && user.getEntrepriseId() != null
                && repository.countByEntrepriseIdAndRole(user.getEntrepriseId(), Role.ADMIN) <= 1) {
            throw new ConflictException("LAST_ADMIN",
                    "Impossible de supprimer le dernier administrateur de l'entreprise.");
        }

        repository.delete(user);
    }

    private String encodeOrNull(String rawPassword) {
        return (rawPassword == null || rawPassword.isBlank())
                ? null
                : passwordEncoder.encode(rawPassword);
    }

    /**
     * Charge un utilisateur en respectant le cloisonnement (cas particulier de la
     * ressource Utilisateur) :
     * <ul>
     *   <li>SUPER_ADMIN (plateforme) : ne gère QUE les comptes ADMIN des entreprises ;
     *       tout autre compte est traité comme introuvable (404) ;</li>
     *   <li>ADMIN / autres rôles authentifiés : uniquement les utilisateurs de LEUR
     *       entreprise ; sinon 404 ;</li>
     *   <li>appel sans token (Swagger permissif) : accès autorisé.</li>
     * </ul>
     * Utilisé par findById, update et delete.
     */
    private Utilisateur get(Long id) {
        Utilisateur user = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Utilisateur introuvable : " + id));
        if (currentUser.isAuthenticated()) {
            if (currentUser.isSuperAdmin()) {
                if (user.getRole() != Role.ADMIN) {
                    throw new ResourceNotFoundException("Utilisateur introuvable : " + id);
                }
            } else {
                Long own = currentUser.getEntrepriseId();
                if (own == null || !own.equals(user.getEntrepriseId())) {
                    throw new ResourceNotFoundException("Utilisateur introuvable : " + id);
                }
            }
        }
        return user;
    }
}
