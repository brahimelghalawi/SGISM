package mr.sgisme.stock_service.dto;

import lombok.Data;

import java.math.BigDecimal;

@Data
public class ArticleResponse {
    private Long id;
    private String reference;
    private String designation;
    private String description;
    private String unite;
    private BigDecimal prixUnitaire;
    private String codeBarre;
    private int seuilMin;
    private String imageUrl;
    private Long categorieId;
    private String categorieNom;
    private Long entrepriseId;
}
