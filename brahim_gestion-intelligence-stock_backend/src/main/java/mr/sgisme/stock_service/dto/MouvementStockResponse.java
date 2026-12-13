package mr.sgisme.stock_service.dto;

import lombok.Data;
import mr.sgisme.stock_service.enums.TypeMouvement;

import java.time.LocalDateTime;

@Data
public class MouvementStockResponse {
    private Long id;
    /** Numéro de référence lisible (ex. MVT-2026-0001) ; null pour les anciens mouvements. */
    private String reference;
    private TypeMouvement type;
    private int quantite;
    private LocalDateTime dateMouvement;
    private String motif;
    private Long articleId;
    private String articleDesignation;
    private Long entrepotId;
    private String entrepotNom;
    /** Entrepôt de destination (id + nom), présent uniquement pour les TRANSFERT. */
    private Long entrepotDestinationId;
    private String entrepotDestinationNom;
    private Long utilisateurId;
    private Long entrepriseId;
}
