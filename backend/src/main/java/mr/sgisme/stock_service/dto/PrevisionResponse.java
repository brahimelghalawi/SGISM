package mr.sgisme.stock_service.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class PrevisionResponse {
    private Long id;
    private String periode;
    private BigDecimal consommationMoyenne;
    private int quantiteSuggeree;
    private LocalDate dateRuptureEstimee;
    private Long articleId;
    private String articleDesignation;
    private Long entrepriseId;
}
