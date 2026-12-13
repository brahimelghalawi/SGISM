package mr.sgisme.stock_service.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class EntrepotRequest {
    @NotBlank
    private String nom;
    private String adresse;
    private String responsable;
    private Long entrepriseId;
}
