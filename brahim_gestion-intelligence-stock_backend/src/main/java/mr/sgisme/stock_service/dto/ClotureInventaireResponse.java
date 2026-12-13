package mr.sgisme.stock_service.dto;

import lombok.Builder;
import lombok.Data;
import mr.sgisme.stock_service.enums.StatutInventaire;

/** Récapitulatif renvoyé à la clôture d'un inventaire. */
@Data
@Builder
public class ClotureInventaireResponse {
    private Long inventaireId;
    private StatutInventaire statut;
    /** Nombre total de lignes de l'inventaire. */
    private int nombreLignes;
    /** Nombre de lignes effectivement comptées (quantitePhysique renseignée). */
    private int nombreLignesComptees;
    /** Nombre de lignes comptées présentant un écart != 0. */
    private int nombreEcarts;
    /** Nombre d'ajustements de stock réellement appliqués (= nombre d'écarts). */
    private int nombreAjustements;
}
