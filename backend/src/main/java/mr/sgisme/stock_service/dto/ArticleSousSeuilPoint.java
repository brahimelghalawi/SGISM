package mr.sgisme.stock_service.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Un article dont le stock total est passé sous le seuil mini, pour le rapport
 * "à réapprovisionner" (trié par criticité = {@link #manque} décroissant).
 *
 * @see mr.sgisme.stock_service.service.RapportService#articlesSousSeuil()
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ArticleSousSeuilPoint {

    private Long articleId;
    private String articleNom;

    /** Stock total tous entrepôts confondus. */
    private long stockTotal;
    private int seuilMin;

    /** Quantité manquante pour revenir au seuil : {@code seuilMin - stockTotal} (&gt; 0). */
    private long manque;
}
