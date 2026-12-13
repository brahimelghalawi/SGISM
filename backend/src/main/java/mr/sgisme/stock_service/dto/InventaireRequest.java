package mr.sgisme.stock_service.dto;

import lombok.Data;
import mr.sgisme.stock_service.enums.StatutInventaire;

import java.time.LocalDate;

@Data
public class InventaireRequest {
    private LocalDate dateInventaire;
    private StatutInventaire statut;
    private Long entrepotId;
    private Long utilisateurId;
    private Long entrepriseId;
}
