package mr.sgisme.stock_service.security;

import org.springframework.security.access.prepost.PreAuthorize;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * Gestion des comptes utilisateurs. Réservé à :
 * <ul>
 *   <li>SUPER_ADMIN : ne gère que les comptes ADMIN des entreprises (cf. isolation phase 1) ;</li>
 *   <li>ADMIN : gère les utilisateurs de SON entreprise (gestionnaire / magasinier / décideur).</li>
 * </ul>
 * Les autres rôles n'ont aucun accès à la gestion des utilisateurs -> 403.
 */
@Target({ElementType.METHOD, ElementType.TYPE})
@Retention(RetentionPolicy.RUNTIME)
@PreAuthorize("hasAnyRole('SUPER_ADMIN','ADMIN')")
public @interface CanManageUsers {
}
