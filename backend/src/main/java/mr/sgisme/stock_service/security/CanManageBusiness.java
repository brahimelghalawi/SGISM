package mr.sgisme.stock_service.security;

import org.springframework.security.access.prepost.PreAuthorize;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * ÉCRITURE DE GESTION / actions sensibles sur les données métier : création, modification
 * et suppression du référentiel (articles, catégories, entrepôts, stocks), suppression de
 * mouvements/inventaires/alertes, CRUD des prévisions persistées.
 * <p>
 * Réservé à ADMIN et GESTIONNAIRE. Le MAGASINIER (exécution seule, pas de suppression de
 * référentiel), le DECIDEUR (lecture) et le SUPER_ADMIN (plateforme) en sont exclus -> 403.
 */
@Target({ElementType.METHOD, ElementType.TYPE})
@Retention(RetentionPolicy.RUNTIME)
@PreAuthorize("hasAnyRole('ADMIN','GESTIONNAIRE')")
public @interface CanManageBusiness {
}
