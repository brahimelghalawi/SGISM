package mr.sgisme.stock_service.dto;

import lombok.Data;
import mr.sgisme.stock_service.enums.StatutInventaire;

import java.time.LocalDate;
import java.util.List;

@Data
public class InventaireResponse {
    private Long id;
    private LocalDate dateInventaire;
    private StatutInventaire statut;
    private Long entrepotId;
    private String entrepotNom;
    private Long utilisateurId;
    private Long entrepriseId;
    /** Lignes de comptage. Renseignées sur les endpoints de détail (démarrer, findById). */
    private List<LigneInventaireResponse> lignes;
}
