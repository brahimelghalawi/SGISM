package mr.sgisme.stock_service.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

/**
 * Démarrage d'une session de comptage. L'entreprise et l'utilisateur sont déduits
 * du contexte/token ; seul l'entrepôt à inventorier est requis. {@code entrepriseId}
 * n'est pris en compte que pour un SUPER_ADMIN (sinon forcé depuis le token).
 */
@Data
public class DemarrerInventaireRequest {

    @NotNull(message = "L'entrepôt à inventorier est requis (entrepotId).")
    private Long entrepotId;

    private Long entrepriseId;
}
