package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.EntrepriseRequest;
import mr.sgisme.stock_service.dto.EntrepriseResponse;
import mr.sgisme.stock_service.entity.Entreprise;
import mr.sgisme.stock_service.enums.StatutEntreprise;
import mr.sgisme.stock_service.exception.ForbiddenException;
import mr.sgisme.stock_service.exception.ResourceNotFoundException;
import mr.sgisme.stock_service.mapper.EntrepriseMapper;
import mr.sgisme.stock_service.repository.AlerteRepository;
import mr.sgisme.stock_service.repository.ArticleRepository;
import mr.sgisme.stock_service.repository.CategorieRepository;
import mr.sgisme.stock_service.repository.EntrepotRepository;
import mr.sgisme.stock_service.repository.EntrepriseRepository;
import mr.sgisme.stock_service.repository.InventaireRepository;
import mr.sgisme.stock_service.repository.LigneInventaireRepository;
import mr.sgisme.stock_service.repository.MouvementStockRepository;
import mr.sgisme.stock_service.repository.PrevisionRepository;
import mr.sgisme.stock_service.repository.StockRepository;
import mr.sgisme.stock_service.repository.UtilisateurRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.service.EntrepriseService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collections;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class EntrepriseServiceImpl implements EntrepriseService {

    private final EntrepriseRepository repository;
    private final EntrepriseMapper mapper;
    private final CurrentUserContext currentUser;

    // Dépôts des données rattachées à une entreprise : utilisés pour la suppression
    // en cascade manuelle (l'entreprise n'a pas de relation JPA cascade, les entités
    // métier portent un simple champ entreprise_id).
    private final LigneInventaireRepository ligneInventaireRepository;
    private final MouvementStockRepository mouvementStockRepository;
    private final AlerteRepository alerteRepository;
    private final PrevisionRepository previsionRepository;
    private final StockRepository stockRepository;
    private final InventaireRepository inventaireRepository;
    private final ArticleRepository articleRepository;
    private final CategorieRepository categorieRepository;
    private final EntrepotRepository entrepotRepository;
    private final UtilisateurRepository utilisateurRepository;

    @Override
    @Transactional(readOnly = true)
    public List<EntrepriseResponse> findAll() {
        // Utilisateur normal authentifié -> il ne voit que sa propre entreprise.
        // SUPER_ADMIN ou appel sans token -> toutes les entreprises.
        if (currentUser.isAuthenticated() && !currentUser.isSuperAdmin()) {
            Long entrepriseId = currentUser.getEntrepriseId();
            if (entrepriseId == null) {
                return Collections.emptyList();
            }
            return repository.findById(entrepriseId)
                    .map(e -> List.of(mapper.toResponse(e)))
                    .orElse(Collections.emptyList());
        }
        return mapper.toResponseList(repository.findAll());
    }

    @Override
    @Transactional(readOnly = true)
    public EntrepriseResponse findById(Long id) {
        return mapper.toResponse(get(id));
    }

    @Override
    public EntrepriseResponse create(EntrepriseRequest request) {
        Entreprise entity = mapper.toEntity(request);
        // Une entreprise créée est ACTIVE par défaut : statut = source de vérité
        // pour le compteur « entreprises actives » (countByStatut) ET pour le badge
        // de la liste. Sans cela une entreprise au statut null s'afficherait
        // « Active » dans la liste mais ne serait PAS comptée -> incohérence.
        if (entity.getStatut() == null) {
            entity.setStatut(StatutEntreprise.ACTIVE);
        }
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public EntrepriseResponse update(Long id, EntrepriseRequest request) {
        Entreprise entity = get(id);
        mapper.update(request, entity);
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    public EntrepriseResponse setStatut(Long id, StatutEntreprise statut) {
        Entreprise entity = get(id);
        entity.setStatut(statut);
        return mapper.toResponse(repository.save(entity));
    }

    /**
     * Suppression DÉFINITIVE (hard delete) d'une entreprise ET de toutes ses
     * données associées.
     * <p>
     * Réservé au SUPER_ADMIN (contrôle métier : la sécurité HTTP reste permitAll,
     * mais on renvoie 403 si l'appelant authentifié n'est pas SUPER_ADMIN ; un
     * appel sans token reste autorisé, cohérent avec le mode permissif Swagger).
     * <p>
     * La suppression est faite EN CASCADE manuelle, des entités enfants vers les
     * parents, pour respecter les contraintes de clés étrangères, le tout dans la
     * transaction de la méthode (@Transactional sur la classe) : soit tout réussit,
     * soit rien (rollback).
     */
    @Override
    public void delete(Long id) {
        Entreprise entreprise = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Entreprise introuvable : " + id));

        // Autorisation métier : seul le SUPER_ADMIN peut supprimer une entreprise.
        if (currentUser.isAuthenticated() && !currentUser.isSuperAdmin()) {
            throw new ForbiddenException(
                    "Seul un super administrateur peut supprimer une entreprise.");
        }

        // Garde-fou : on ne supprime jamais sa propre entreprise de rattachement
        // (le SUPER_ADMIN plateforme n'en a pas, mais on protège le cas).
        Long ownEntrepriseId = currentUser.getEntrepriseId();
        if (ownEntrepriseId != null && ownEntrepriseId.equals(id)) {
            throw new ForbiddenException(
                    "Vous ne pouvez pas supprimer votre propre entreprise.");
        }

        // Garde-fou : une éventuelle entreprise « système » est protégée.
        String nom = entreprise.getNom();
        if (nom != null) {
            String n = nom.trim().toLowerCase();
            if (n.equals("système") || n.equals("systeme") || n.equals("system")) {
                throw new ForbiddenException(
                        "L'entreprise système ne peut pas être supprimée.");
            }
        }

        // Cascade manuelle, dans l'ordre des dépendances de clés étrangères
        // (enfants -> parents). L'ordre est essentiel pour ne pas violer de FK.
        ligneInventaireRepository.deleteByEntrepriseId(id);   // -> inventaire, article
        mouvementStockRepository.deleteByEntrepriseId(id);    // -> article, entrepot, utilisateur
        alerteRepository.deleteByEntrepriseId(id);            // -> article
        previsionRepository.deleteByEntrepriseId(id);         // -> article
        stockRepository.deleteByEntrepriseId(id);             // -> article, entrepot
        inventaireRepository.deleteByEntrepriseId(id);        // -> entrepot, utilisateur
        articleRepository.deleteByEntrepriseId(id);           // -> categorie
        categorieRepository.deleteByEntrepriseId(id);
        entrepotRepository.deleteByEntrepriseId(id);
        utilisateurRepository.deleteByEntrepriseId(id);
        repository.delete(entreprise);
    }

    /**
     * Charge une entreprise en respectant l'isolation multi-entreprise (cas particulier
     * de la ressource Entreprise) :
     * <ul>
     *   <li>SUPER_ADMIN : accès à TOUTES les entreprises — c'est son rôle (gestion des
     *       tenants) ; il est donc exempté du contrôle ;</li>
     *   <li>utilisateur normal authentifié (ADMIN, etc.) : accès à SA seule entreprise ;
     *       toute autre est traitée comme introuvable (404) ;</li>
     *   <li>appel sans token (Swagger permissif) : accès autorisé.</li>
     * </ul>
     * Utilisé par findById, update et setStatut.
     */
    private Entreprise get(Long id) {
        Entreprise entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Entreprise introuvable : " + id));
        if (currentUser.isAuthenticated() && !currentUser.isSuperAdmin()) {
            Long own = currentUser.getEntrepriseId();
            if (own == null || !own.equals(id)) {
                throw new ResourceNotFoundException("Entreprise introuvable : " + id);
            }
        }
        return entity;
    }
}
