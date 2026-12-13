package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.LigneInventaireRequest;
import mr.sgisme.stock_service.dto.LigneInventaireResponse;
import mr.sgisme.stock_service.entity.LigneInventaire;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface LigneInventaireMapper {

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "inventaire.id", source = "inventaireId")
    @Mapping(target = "article.id", source = "articleId")
    LigneInventaire toEntity(LigneInventaireRequest request);

    @Mapping(target = "inventaireId", source = "inventaire.id")
    @Mapping(target = "articleId", source = "article.id")
    @Mapping(target = "articleDesignation", source = "article.designation")
    LigneInventaireResponse toResponse(LigneInventaire entity);

    List<LigneInventaireResponse> toResponseList(List<LigneInventaire> entities);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "inventaire.id", source = "inventaireId")
    @Mapping(target = "article.id", source = "articleId")
    // L'entreprise de rattachement n'est JAMAIS modifiable depuis le client : elle est
    // fixée par le contexte à la création et reste immuable en édition (pas de réassignation).
    @Mapping(target = "entrepriseId", ignore = true)
    void update(LigneInventaireRequest request, @MappingTarget LigneInventaire entity);
}
