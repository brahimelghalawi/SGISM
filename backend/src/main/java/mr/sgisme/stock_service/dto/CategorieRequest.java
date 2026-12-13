package mr.sgisme.stock_service.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class CategorieRequest {
    @NotBlank
    private String nom;
    private String description;
    private Long parentId;
    private Long entrepriseId;
}
