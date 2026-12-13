package mr.sgisme.stock_service.security;

import org.springframework.security.access.prepost.PreAuthorize;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * LECTURE des données métier (articles, catégories, entrepôts, stocks, mouvements,
 * inventaires, alertes, prévisions, rapports).
 * <p>
 * Autorisé à TOUS les rôles d'entreprise. Le {@code SUPER_ADMIN} en est volontairement
 * exclu : administrateur de la plateforme, il n'a AUCUN accès aux données métier d'une
 * entreprise (cohérent avec l'isolation de la phase 1) -> 403.
 */
@Target({ElementType.METHOD, ElementType.TYPE})
@Retention(RetentionPolicy.RUNTIME)
@PreAuthorize("hasAnyRole('ADMIN','GESTIONNAIRE','MAGASINIER','DECIDEUR')")
public @interface CanReadBusiness {
}
