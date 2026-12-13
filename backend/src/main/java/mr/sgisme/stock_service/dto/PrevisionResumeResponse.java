package mr.sgisme.stock_service.dto;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDate;

/**
 * Ligne de résumé de prévision pour un article, destinée au tableau
 * "articles à risque" (liste de tous les articles de l'entreprise courante).
 *
 * @see mr.sgisme.stock_service.service.PrevisionService#calculerResume(Integer)
 */
@Data
@Builder
public class PrevisionResumeResponse {

    private Long articleId;
    private String articleNom;

    private int stockActuel;
    private int seuilMin;

    private double consommationMoyenneJournaliere;
    /** {@code null} si consommation = 0. */
    private Long joursAvantRupture;
    /** {@code null} si consommation = 0. */
    private LocalDate dateRuptureEstimee;

    private String fiabilite;

    /** Statut de risque : {@code RUPTURE}, {@code CRITIQUE}, {@code A_SURVEILLER} ou {@code OK}. */
    private String statut;
}
