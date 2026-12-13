package mr.sgisme.stock_service.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import lombok.Data;

/** Saisie/mise à jour de la quantité physique comptée pour une ligne d'inventaire. */
@Data
public class SaisieLigneRequest {

    @NotNull(message = "La quantité physique comptée est requise.")
    @PositiveOrZero(message = "La quantité physique ne peut pas être négative.")
    private Integer quantitePhysique;
}
