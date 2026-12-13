package mr.sgisme.stock_service.dto;

import lombok.Data;

@Data
public class StockResponse {
    private Long id;
    private Long articleId;
    private String articleDesignation;
    private Long entrepotId;
    private String entrepotNom;
    private int quantite;
}
