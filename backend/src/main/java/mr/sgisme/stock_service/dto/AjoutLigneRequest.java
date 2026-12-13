package mr.sgisme.stock_service.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import lombok.Data;

/**
 * Ajout d'une ligne pour un article trouvé physiquement mais absent du stock
 * théorique de l'entrepôt (quantiteTheorique = 0).
 */
@Data
public class AjoutLigneRequest {

    @NotNull(message = "L'article est requis (articleId).")
    private Long articleId;

    @NotNull(message = "La quantité physique comptée est requise.")
    @PositiveOrZero(message = "La quantité physique ne peut pas être négative.")
    private Integer quantitePhysique;
}
