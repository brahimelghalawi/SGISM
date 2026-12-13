package mr.sgisme.stock_service.dto;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDate;
import java.util.List;

/**
 * Résultat d'une prévision calculée À LA VOLÉE pour un article, à partir de
 * l'historique de ses SORTIES. N'est pas persisté (calcul à chaque appel).
 *
 * @see mr.sgisme.stock_service.service.PrevisionService#calculerPourArticle(Long, Integer)
 */
@Data
@Builder
public class PrevisionArticleResponse {

    private Long articleId;
    private String articleNom;

    /** Stock total tous entrepôts confondus (somme des lignes de stock). */
    private int stockActuel;
    private int seuilMin;

    /** Fenêtre d'analyse en jours (paramètre {@code ?jours}, 90 par défaut). */
    private int fenetreJours;
    /** Nombre de mouvements SORTIE pris en compte sur la fenêtre. */
    private int nombreSorties;
    /** Quantité totale sortie sur la fenêtre. */
    private int consommationTotale;

    /** Consommation moyenne journalière = consommationTotale / fenetreJours. */
    private double consommationMoyenneJournaliere;
    /** Dérivé pratique : consommation moyenne hebdomadaire (= journalière x 7). */
    private double consommationMoyenneHebdo;

    /** Nb de jours estimé avant rupture (= stockActuel / consoJour). {@code null} si conso = 0. */
    private Long joursAvantRupture;
    /** Date de rupture estimée (= aujourd'hui + joursAvantRupture). {@code null} si conso = 0. */
    private LocalDate dateRuptureEstimee;

    /** Quantité de réappro suggérée pour couvrir la période cible (voir service). */
    private int quantiteReapproSuggeree;

    /** Indicateur de confiance : {@code FAIBLE}, {@code MOYENNE} ou {@code BONNE}. */
    private String fiabilite;

    /** Série hebdomadaire de la consommation, pour le graphique. */
    private List<HistoriqueConsoPoint> historiqueConso;
}
