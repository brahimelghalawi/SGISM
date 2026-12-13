package mr.sgisme.stock_service.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import mr.sgisme.stock_service.entity.Utilisateur;
import mr.sgisme.stock_service.repository.UtilisateurRepository;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.annotation.Order;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * Runner PONCTUEL et TEMPORAIRE : réinitialise le mot de passe de TOUS les
 * utilisateurs (y compris ceux créés via l'app, que le {@link DataSeeder} ne
 * connaît pas) à « 0000 » (hashé BCrypt).
 * <p>
 * Désactivé par défaut. Pour l'exécuter UNE fois :
 * <pre>
 *   mvnw.cmd spring-boot:run -Dspring-boot.run.arguments=--app.reset-passwords-to-0000=true
 * </pre>
 * (ou ajouter {@code app.reset-passwords-to-0000=true} dans application.properties,
 * démarrer une fois, puis retirer la ligne).
 * <p>
 * S'exécute APRÈS le {@link DataSeeder} (@Order) pour couvrir aussi les comptes
 * seedés. À retirer une fois les tests terminés.
 */
@Component
@RequiredArgsConstructor
@Slf4j
@Order(100)
@ConditionalOnProperty(name = "app.reset-passwords-to-0000", havingValue = "true")
public class PasswordResetRunner implements CommandLineRunner {

    private static final String RESET_PASSWORD = "0000";

    private final UtilisateurRepository utilisateurRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) {
        List<Utilisateur> users = utilisateurRepository.findAll();
        String hash = passwordEncoder.encode(RESET_PASSWORD);
        for (Utilisateur u : users) {
            // Même hash pour tous : suffisant pour des tests (BCrypt vérifie le clair "0000").
            u.setMotDePasse(hash);
        }
        utilisateurRepository.saveAll(users);
        log.warn("[RESET] Mot de passe réinitialisé à \"{}\" pour {} utilisateur(s). "
                + "PENSEZ à désactiver app.reset-passwords-to-0000 après usage.",
                RESET_PASSWORD, users.size());
    }
}
