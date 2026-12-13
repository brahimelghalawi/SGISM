package mr.sgisme.stock_service.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Un point de la série temporelle "mouvements par jour" (entrées vs sorties).
 * <p>Seuls les types {@code ENTREE} et {@code SORTIE} sont comptabilisés ici ;
 * {@code TRANSFERT} et {@code AJUSTEMENT} sont ignorés (cf.
 * {@link #mouvements-par-type} pour leur répartition).
 *
 * @see mr.sgisme.stock_service.service.RapportService#mouvementsParJour(Integer)
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class MouvementJourPoint {

    /** Date du point au format ISO {@code yyyy-MM-dd}. */
    private String date;

    private long nbEntrees;
    private long nbSorties;
    private long quantiteEntree;
    private long quantiteSortie;
}
