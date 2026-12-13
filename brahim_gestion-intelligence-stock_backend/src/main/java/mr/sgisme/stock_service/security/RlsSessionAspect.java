package mr.sgisme.stock_service.security;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lombok.extern.slf4j.Slf4j;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.annotation.Before;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronizationManager;

/**
 * Row-Level Security (phase 3, defense-in-depth) — propagation de l'entreprise courante
 * vers PostgreSQL.
 * <p>
 * Pour CHAQUE méthode de service métier ({@code service.impl..*}), et UNIQUEMENT si le
 * flag {@code app.rls.enabled=true}, cet aspect positionne — dans la transaction courante,
 * via {@code set_config(..., is_local = true)} — les variables de session lues par les
 * policies SQL :
 * <ul>
 *   <li>utilisateur métier authentifié (non SUPER_ADMIN) : {@code app.current_entreprise_id=
 *       <entrepriseId du JWT>} -> PostgreSQL ne renvoie que les lignes de cette entreprise,
 *       même si le SQL applicatif se trompait ;</li>
 *   <li>SUPER_ADMIN : on ne positionne RIEN (il ne touche pas aux données métier, déjà 403
 *       en phase 2 ; il gère entreprises/utilisateurs, tables NON soumises au RLS) ;</li>
 *   <li>aucun contexte de sécurité (traitement interne : seed au démarrage, etc.) : on ne
 *       touche à rien.</li>
 * </ul>
 * Les policies SQL traitent «variable absente» comme un contexte SYSTÈME qui voit tout
 * (indispensable pour le seed / SUPER_ADMIN) et «variable posée» comme une restriction stricte
 * à l'entreprise. Aucun réglage au niveau du rôle DB n'est requis (pas besoin de superuser).
 *
 * <h4>Pourquoi {@code set_config(..., true)} (transaction-local)</h4>
 * La valeur est automatiquement remise à zéro à la fin de la transaction : aucune fuite
 * d'une requête à l'autre via le pool de connexions HikariCP. L'aspect s'exécute DANS la
 * transaction grâce à l'ordonnancement fixé par {@code RlsTransactionConfig}.
 *
 * <h4>Limites (documentées)</h4>
 * <ul>
 *   <li>L'enforcement RLS n'est actif que pour les accès passant par la couche service
 *       (tout le trafic HTTP métier y passe). Un accès sans contexte (seed au démarrage) est
 *       volontairement traité comme «système» par les policies (voit tout).</li>
 *   <li>RLS est une 3e couche : si l'aspect ne s'armait pas pour une requête métier, la
 *       variable resterait absente -> policy «système» -> on retombe sur l'isolation applicative
 *       (phase 1) + rôles (phase 2). C'est une dégradation gracieuse (defense-in-depth), pas une
 *       ouverture : les phases 1 & 2 restent en place.</li>
 * </ul>
 */
@Aspect
@Component
@Order(Ordered.LOWEST_PRECEDENCE) // le plus interne -> s'exécute DANS la transaction (cf. RlsTransactionConfig)
@Slf4j
public class RlsSessionAspect {

    private final CurrentUserContext currentUser;
    private final boolean rlsEnabled;

    @PersistenceContext
    private EntityManager entityManager;

    public RlsSessionAspect(CurrentUserContext currentUser,
                            @Value("${app.rls.enabled:false}") boolean rlsEnabled) {
        this.currentUser = currentUser;
        this.rlsEnabled = rlsEnabled;
    }

    @Before("execution(* mr.sgisme.stock_service.service.impl..*(..))")
    public void applyRlsSessionContext() {
        if (!rlsEnabled) {
            return; // Flag OFF -> comportement identique aux phases 1 & 2 (aucun SET).
        }
        // set_config(..., is_local=true) exige une transaction active ; sinon on s'abstient.
        if (!TransactionSynchronizationManager.isActualTransactionActive()) {
            return;
        }
        if (!currentUser.isAuthenticated()) {
            // Traitement interne (seed, etc.) -> variable absente -> policy «système» (voit tout).
            return;
        }
        if (currentUser.isSuperAdmin()) {
            // Ne touche pas aux données métier (403 en phase 2) -> on ne pose rien.
            return;
        }
        // Utilisateur métier : on ARME l'isolation DB pour cette transaction. Un entrepriseId
        // absent (cas anormal) est forcé à 0 -> aucune entreprise -> 0 ligne (fail-safe).
        Long entrepriseId = currentUser.getEntrepriseId();
        setConfig("app.current_entreprise_id", String.valueOf(entrepriseId == null ? 0L : entrepriseId));
    }

    /** Positionne une variable de session PostgreSQL, locale à la transaction courante. */
    private void setConfig(String name, String value) {
        entityManager.createNativeQuery("select set_config(?1, ?2, true)")
                .setParameter(1, name)
                .setParameter(2, value)
                .getSingleResult();
    }
}
