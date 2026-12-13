package mr.sgisme.stock_service.security;

import org.springframework.security.access.prepost.PreAuthorize;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * Réservé au SUPER_ADMIN (administrateur de la plateforme) : gestion des entreprises
 * (création / activation / désactivation / suppression) et statistiques globales.
 */
@Target({ElementType.METHOD, ElementType.TYPE})
@Retention(RetentionPolicy.RUNTIME)
@PreAuthorize("hasRole('SUPER_ADMIN')")
public @interface IsSuperAdmin {
}
