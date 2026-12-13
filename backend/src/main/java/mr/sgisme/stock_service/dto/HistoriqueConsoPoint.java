package mr.sgisme.stock_service.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Un point de la série temporelle de consommation (SORTIES agrégées par semaine),
 * destiné à alimenter un graphique côté application (fl_chart).
 * <p>Format volontairement simple et constant : un libellé de période (date de début
 * de la semaine, au format ISO {@code yyyy-MM-dd}) et la quantité consommée sur la semaine.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class HistoriqueConsoPoint {
    /** Date de début de la semaine (ISO {@code yyyy-MM-dd}). */
    private String periode;
    /** Quantité totale sortie sur cette semaine. */
    private int quantite;
}
