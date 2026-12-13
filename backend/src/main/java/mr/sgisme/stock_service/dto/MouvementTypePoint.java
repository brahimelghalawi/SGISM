package mr.sgisme.stock_service.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Répartition des mouvements pour un type donné, sur la fenêtre demandée
 * (destiné à un graphique camembert/donut).
 *
 * @see mr.sgisme.stock_service.service.RapportService#mouvementsParType(Integer)
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class MouvementTypePoint {

    /** {@code ENTREE} | {@code SORTIE} | {@code TRANSFERT} | {@code AJUSTEMENT}. */
    private String type;

    /** Nombre de mouvements de ce type. */
    private long nombre;

    /** Quantité totale cumulée pour ce type. */
    private long quantiteTotale;
}
