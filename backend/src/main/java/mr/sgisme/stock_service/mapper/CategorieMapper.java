package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.CategorieRequest;
import mr.sgisme.stock_service.dto.CategorieResponse;
import mr.sgisme.stock_service.entity.Categorie;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface CategorieMapper {

    @Mapping(target = "id", ignore = true)
    Categorie toEntity(CategorieRequest request);

    CategorieResponse toResponse(Categorie entity);

    List<CategorieResponse> toResponseList(List<Categorie> entities);

    @Mapping(target = "id", ignore = true)
    // L'entreprise de rattachement n'est JAMAIS modifiable depuis le client : elle
    // est fixée par le contexte du user connecté à la création et reste immuable
    // en édition (on ignore donc toute valeur envoyée -> pas de réassignation).
    @Mapping(target = "entrepriseId", ignore = true)
    void update(CategorieRequest request, @MappingTarget Categorie entity);
}
