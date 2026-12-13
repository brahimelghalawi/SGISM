package mr.sgisme.stock_service.security;

import org.springframework.security.access.prepost.PreAuthorize;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * ÉCRITURE OPÉRATIONNELLE : actes d'exécution du quotidien du magasin — création de
 * mouvements de stock, déroulé de l'inventaire (démarrer, saisir, ajouter, clôturer),
 * marquage d'alertes comme lues.
 * <p>
 * Autorisé à ADMIN, GESTIONNAIRE et MAGASINIER. Le DECIDEUR (lecture/pilotage seul) et
 * le SUPER_ADMIN (plateforme) en sont exclus -> 403.
 */
@Target({ElementType.METHOD, ElementType.TYPE})
@Retention(RetentionPolicy.RUNTIME)
@PreAuthorize("hasAnyRole('ADMIN','GESTIONNAIRE','MAGASINIER')")
public @interface CanOperateBusiness {
}
