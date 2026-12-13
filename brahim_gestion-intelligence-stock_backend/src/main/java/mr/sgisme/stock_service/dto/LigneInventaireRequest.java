package mr.sgisme.stock_service.dto;

import lombok.Data;

@Data
public class LigneInventaireRequest {
    private Long inventaireId;
    private Long articleId;
    private int quantiteTheorique;
    private Integer quantitePhysique;
    private Integer ecart;
    private Long entrepriseId;
}
