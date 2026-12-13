package mr.sgisme.stock_service.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;
import mr.sgisme.stock_service.enums.Role;

@Data
public class UtilisateurRequest {
    @NotBlank
    private String nom;
    private String prenom;
    @Email
    private String email;
    private String motDePasse;
    private Role role;
    private boolean actif;
    private Long entrepriseId;
}
