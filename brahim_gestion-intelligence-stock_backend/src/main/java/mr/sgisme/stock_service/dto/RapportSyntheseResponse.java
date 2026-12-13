package mr.sgisme.stock_service.dto;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;

/**
 * Vue d'ensemble chiffrée de l'entreprise courante (carte de KPI du rapport).
 *
 * @see mr.sgisme.stock_service.service.RapportService#synthese()
 */
@Data
@Builder
public class RapportSyntheseResponse {

    /** Nombre d'articles de l'entreprise. */
    private long nbArticles;

    /** Nombre d'entrepôts de l'entreprise. */
    private long nbEntrepots;

    /** Nombre d'alertes encore actives (statut {@code NON_LUE}). */
    private long nbAlertesActives;

    /** Valeur monétaire totale du stock : somme(stock × prixUnitaire) tous entrepôts. */
    private BigDecimal valeurStockTotale;

    /** Nombre d'articles dont le stock total est inférieur ou égal au seuil mini. */
    private long nbArticlesSousSeuil;

    /** Nombre de mouvements de stock sur les 30 derniers jours. */
    private long nbMouvements30j;
}
