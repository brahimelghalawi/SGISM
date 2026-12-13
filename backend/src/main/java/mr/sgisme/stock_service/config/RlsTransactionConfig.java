package mr.sgisme.stock_service.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.core.Ordered;
import org.springframework.transaction.annotation.EnableTransactionManagement;

/**
 * Rend l'ordre de l'intercepteur transactionnel EXPLICITE afin que l'aspect RLS
 * ({@code RlsSessionAspect}) puisse s'exécuter À L'INTÉRIEUR de la transaction.
 * <p>
 * Rappel de l'ordonnancement AOP : une précédence plus HAUTE (valeur d'ordre plus
 * BASSE) enveloppe (s'exécute plus à l'extérieur). Par défaut Spring Boot place
 * l'intercepteur transactionnel à {@link Ordered#LOWEST_PRECEDENCE} (le plus interne).
 * On le remonte d'un cran ({@code LOWEST_PRECEDENCE - 1}) pour que l'aspect RLS,
 * placé à {@code LOWEST_PRECEDENCE}, devienne le plus interne et tourne donc DANS la
 * transaction (indispensable pour {@code SET LOCAL} / {@code set_config(..., true)}).
 * <p>
 * Réplique à l'identique les réglages par défaut de Spring Boot ({@code proxyTargetClass=true},
 * mode PROXY) : seul l'ordre change, et ce décalage d'un cran est inerte tant que RLS
 * est désactivé (l'aspect sort immédiatement si {@code app.rls.enabled=false}).
 * La sécurité de méthode (@PreAuthorize, phase 2) reste à une précédence bien plus haute
 * et continue de s'exécuter à l'extérieur de la transaction, comme avant.
 */
@Configuration(proxyBeanMethods = false)
@EnableTransactionManagement(order = Ordered.LOWEST_PRECEDENCE - 1, proxyTargetClass = true)
public class RlsTransactionConfig {
}
