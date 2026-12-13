package mr.sgisme.stock_service.dto;

import lombok.Data;

@Data
public class CategorieResponse {
    private Long id;
    private String nom;
    private String description;
    private Long parentId;
    private Long entrepriseId;
}
