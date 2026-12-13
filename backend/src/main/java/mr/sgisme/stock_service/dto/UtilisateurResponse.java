package mr.sgisme.stock_service.dto;

import lombok.Data;
import mr.sgisme.stock_service.enums.Role;

@Data
public class UtilisateurResponse {
    private Long id;
    private String nom;
    private String prenom;
    private String email;
    private Role role;
    private boolean actif;
    private Long entrepriseId;
}
