package mr.sgisme.stock_service.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Valeur du stock agrégée pour une catégorie (graphique donut/barres).
 * <p>Les articles sans catégorie sont regroupés sous le libellé
 * {@code "Sans catégorie"} ({@link #categorieId} {@code null}).
 *
 * @see mr.sgisme.stock_service.service.RapportService#valeurStockParCategorie()
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ValeurCategoriePoint {

    /** {@code null} pour le regroupement "Sans catégorie". */
    private Long categorieId;
    private String categorieNom;

    /** Somme(stock × prixUnitaire) des articles de la catégorie. */
    private BigDecimal valeur;
}
