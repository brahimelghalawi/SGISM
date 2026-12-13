package mr.sgisme.stock_service.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Statistiques GLOBALES non sensibles destinées au SUPER_ADMIN (administrateur plateforme).
 * Ne contient AUCune donnée métier d'une entreprise : uniquement des compteurs agrégés.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class AdminStatsResponse {
    private long nbEntreprises;
    private long nbEntreprisesActives;
    private long nbUtilisateurs;
}
