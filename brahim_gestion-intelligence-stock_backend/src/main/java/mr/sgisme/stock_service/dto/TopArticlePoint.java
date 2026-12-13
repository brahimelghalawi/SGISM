package mr.sgisme.stock_service.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Un article du classement "top articles" (graphique en barres horizontales).
 * <p>La signification de {@link #valeur} dépend du critère demandé :
 * nombre de mouvements, quantité totale sortie, ou valeur monétaire du stock.
 *
 * @see mr.sgisme.stock_service.service.RapportService#topArticles(String, Integer, Integer)
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TopArticlePoint {

    private Long articleId;
    private String articleNom;

    /** Valeur du critère (mouvements, sorties ou valeur de stock). */
    private BigDecimal valeur;
}
