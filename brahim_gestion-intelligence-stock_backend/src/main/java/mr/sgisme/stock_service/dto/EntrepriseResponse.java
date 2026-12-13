package mr.sgisme.stock_service.dto;

import lombok.Data;
import mr.sgisme.stock_service.enums.StatutEntreprise;

import java.time.LocalDate;

@Data
public class EntrepriseResponse {
    private Long id;
    private String nom;
    private String adresse;
    private String telephone;
    private String email;
    private LocalDate dateCreation;
    private StatutEntreprise statut;
}
