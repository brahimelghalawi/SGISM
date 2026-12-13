package mr.sgisme.stock_service.dto;

import lombok.Data;

@Data
public class StockRequest {
    private Long articleId;
    private Long entrepotId;
    private int quantite;
}
