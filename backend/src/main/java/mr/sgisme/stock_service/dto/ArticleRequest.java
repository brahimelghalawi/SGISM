package mr.sgisme.stock_service.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class ArticleRequest {
    private String reference;
    @NotBlank
    private String designation;
    private String description;
    private String unite;
    private BigDecimal prixUnitaire;
    private String codeBarre;
    private int seuilMin;
    private String imageUrl;
    private Long categorieId;
    private Long entrepriseId;

    /** Entrepôt de rattachement à la création (crée la ligne de stock initiale). */
    private Long entrepotId;
    /** Quantité initiale placée dans l'entrepôt à la création (par défaut 0). */
    private int quantiteInitiale;
}
