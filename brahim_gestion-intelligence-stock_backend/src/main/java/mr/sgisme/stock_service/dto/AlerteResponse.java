package mr.sgisme.stock_service.dto;

import lombok.Data;
import mr.sgisme.stock_service.enums.StatutAlerte;

import java.time.LocalDateTime;

@Data
public class AlerteResponse {
    private Long id;
    private String type;
    private String message;
    private LocalDateTime dateCreation;
    private StatutAlerte statut;
    private Long articleId;
    private String articleDesignation;
    private Long entrepriseId;
}
