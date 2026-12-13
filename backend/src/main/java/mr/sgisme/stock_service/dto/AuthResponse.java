package mr.sgisme.stock_service.dto;

import lombok.Builder;
import lombok.Data;
import mr.sgisme.stock_service.enums.Role;

/**
 * Réponse d'authentification (login) et d'introspection (/me).
 * Pour /me, le champ {@code token} est nul.
 */
@Data
@Builder
public class AuthResponse {
    private String token;
    private Long userId;
    private String nom;
    private String prenom;
    private String email;
    private Role role;
    private Long entrepriseId;
    private String entrepriseNom;
}
