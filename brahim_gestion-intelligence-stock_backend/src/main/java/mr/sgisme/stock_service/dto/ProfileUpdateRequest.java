package mr.sgisme.stock_service.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;

/**
 * Mise à jour du profil de l'utilisateur COURANT (identifié par le token).
 * <p>
 * Volontairement limité aux champs personnels : ni le rôle ni l'entreprise ne
 * peuvent être modifiés par ce biais. {@code motDePasse} est optionnel : vide /
 * null = mot de passe inchangé ; renseigné = re-hashé en BCrypt côté serveur.
 */
@Data
public class ProfileUpdateRequest {
    @NotBlank
    private String nom;
    private String prenom;
    @Email
    private String email;
    private String motDePasse;
}
