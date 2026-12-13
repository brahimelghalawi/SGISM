package mr.sgisme.stock_service.dto;

import lombok.Data;

@Data
public class LigneInventaireResponse {
    private Long id;
    private Long inventaireId;
    private Long articleId;
    private String articleDesignation;
    private int quantiteTheorique;
    private Integer quantitePhysique;
    private Integer ecart;
    private Long entrepriseId;
}
