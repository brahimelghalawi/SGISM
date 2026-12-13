package mr.sgisme.stock_service.dto;

import lombok.Data;

@Data
public class EntrepotResponse {
    private Long id;
    private String nom;
    private String adresse;
    private String responsable;
    private Long entrepriseId;
}
