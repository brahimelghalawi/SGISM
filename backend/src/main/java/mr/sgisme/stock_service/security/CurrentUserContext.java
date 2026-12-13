package mr.sgisme.stock_service.security;

import mr.sgisme.stock_service.enums.Role;
import org.springframework.stereotype.Component;

import java.util.Objects;

/**
 * Contexte de l'utilisateur courant, stocké en ThreadLocal et alimenté par le
 * {@link JwtAuthFilter} à chaque requête (puis nettoyé en fin de requête).
 * <p>
 * Centralise les règles de filtrage multi-entreprise. En l'absence de token
 * (ex : appel direct Swagger), le contexte reste vide -> comportement permissif.
 */
@Component
public class CurrentUserContext {

    /**
     * Valeur de filtre "entreprise" qui ne correspond à AUCUNE entreprise réelle.
     * Utilisée pour interdire au SUPER_ADMIN l'accès aux données métier : un
     * {@code findByEntrepriseId(NO_BUSINESS_ACCESS)} renvoie toujours une liste vide.
     */
    public static final Long NO_BUSINESS_ACCESS = -1L;

    /** Données extraites du JWT pour la requête courante. */
    public record UserCtx(Long userId, Role role, Long entrepriseId,
                          boolean authenticated) {
    }

    private static final ThreadLocal<UserCtx> HOLDER = new ThreadLocal<>();

    public void set(UserCtx ctx) {
        HOLDER.set(ctx);
    }

    public void clear() {
        HOLDER.remove();
    }

    public UserCtx get() {
        return HOLDER.get();
    }

    public boolean isAuthenticated() {
        UserCtx c = HOLDER.get();
        return c != null && c.authenticated();
    }

    public Role getRole() {
        UserCtx c = HOLDER.get();
        return c != null ? c.role() : null;
    }

    public Long getUserId() {
        UserCtx c = HOLDER.get();
        return c != null ? c.userId() : null;
    }

    public Long getEntrepriseId() {
        UserCtx c = HOLDER.get();
        return c != null ? c.entrepriseId() : null;
    }

    public boolean isSuperAdmin() {
        return getRole() == Role.SUPER_ADMIN;
    }

    /**
     * Entreprise sur laquelle filtrer les listes de ressources PLATEFORME (utilisateurs) :
     * <ul>
     *   <li>pas de token -> {@code null} (aucun filtre, on renvoie tout) ;</li>
     *   <li>SUPER_ADMIN -> {@code null} : administrateur plateforme, il voit tous les comptes ;</li>
     *   <li>autres rôles -> leur propre entrepriseId.</li>
     * </ul>
     */
    public Long resolveFilterEntrepriseId() {
        UserCtx c = HOLDER.get();
        if (c == null || !c.authenticated()) {
            return null;
        }
        if (c.role() == Role.SUPER_ADMIN) {
            return null;
        }
        return c.entrepriseId();
    }

    /**
     * Entreprise sur laquelle filtrer les listes de ressources MÉTIER (articles, mouvements,
     * stocks, alertes, inventaires, catégories, entrepôts, prévisions) :
     * <ul>
     *   <li>pas de token -> {@code null} (aucun filtre, permissif Swagger) ;</li>
     *   <li>SUPER_ADMIN -> {@link #NO_BUSINESS_ACCESS} : il ne voit JAMAIS les données privées
     *       d'une entreprise, la liste renvoyée est donc vide ;</li>
     *   <li>autres rôles -> leur propre entrepriseId.</li>
     * </ul>
     */
    public Long resolveBusinessFilterEntrepriseId() {
        UserCtx c = HOLDER.get();
        if (c == null || !c.authenticated()) {
            return null;
        }
        if (c.role() == Role.SUPER_ADMIN) {
            return NO_BUSINESS_ACCESS;
        }
        return c.entrepriseId();
    }

    /**
     * Entreprise à affecter à une ressource créée :
     * <ul>
     *   <li>pas de token -> on fait confiance à la valeur envoyée (permissif Swagger) ;</li>
     *   <li>SUPER_ADMIN -> la valeur envoyée (ex : entreprise cible d'un compte ADMIN créé) ;</li>
     *   <li>autres rôles -> forcé à leur propre entrepriseId (on ne fait pas confiance au client).</li>
     * </ul>
     */
    public Long resolveCreateEntrepriseId(Long requested) {
        UserCtx c = HOLDER.get();
        if (c == null || !c.authenticated()) {
            return requested;
        }
        if (c.role() == Role.SUPER_ADMIN) {
            return requested;
        }
        return c.entrepriseId();
    }

    /**
     * Isolation multi-entreprise sur l'ACCÈS (read / update / delete) à une ressource
     * MÉTIER déjà chargée par son id. Généralise le pattern {@code getScoped} : renvoie
     * {@code true} si la ressource — identifiée par son {@code entrepriseId} — N'appartient
     * PAS à l'entreprise du contexte et doit donc être traitée comme introuvable :
     * <ul>
     *   <li>pas de token (permissif Swagger) -> {@code false} : accès autorisé ;</li>
     *   <li>SUPER_ADMIN -> filtre = {@link #NO_BUSINESS_ACCESS}, aucune ressource métier ne
     *       lui appartient -> {@code true} : pas d'accès aux données métier ;</li>
     *   <li>autres rôles -> {@code true} si l'entreprise de la ressource diffère de la leur.</li>
     * </ul>
     * <p>
     * L'appelant lève un {@code ResourceNotFoundException} (404) — plutôt qu'un 403 — pour
     * ne pas révéler l'existence d'une ressource appartenant à une autre entreprise.
     */
    public boolean isForeignBusinessResource(Long resourceEntrepriseId) {
        Long filtre = resolveBusinessFilterEntrepriseId();
        return filtre != null && !Objects.equals(filtre, resourceEntrepriseId);
    }
}
