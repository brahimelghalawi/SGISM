package mr.sgisme.stock_service.dto;

import lombok.Data;
import mr.sgisme.stock_service.enums.TypeMouvement;

import java.time.LocalDateTime;

@Data
public class MouvementStockRequest {
    private TypeMouvement type;
    private int quantite;
    private LocalDateTime dateMouvement;
    private String motif;
    private Long articleId;
    private Long entrepotId;
    /** Entrepôt de destination — requis uniquement pour les TRANSFERT. */
    private Long entrepotDestinationId;
    private Long utilisateurId;
    private Long entrepriseId;
}
