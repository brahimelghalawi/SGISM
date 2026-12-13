package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.AlerteRequest;
import mr.sgisme.stock_service.dto.AlerteResponse;
import mr.sgisme.stock_service.entity.Alerte;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface AlerteMapper {

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "article.id", source = "articleId")
    Alerte toEntity(AlerteRequest request);

    @Mapping(target = "articleId", source = "article.id")
    @Mapping(target = "articleDesignation", source = "article.designation")
    AlerteResponse toResponse(Alerte entity);

    List<AlerteResponse> toResponseList(List<Alerte> entities);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "article.id", source = "articleId")
    // L'entreprise de rattachement n'est JAMAIS modifiable depuis le client : elle est
    // fixée par le contexte à la création et reste immuable en édition (pas de réassignation).
    @Mapping(target = "entrepriseId", ignore = true)
    void update(AlerteRequest request, @MappingTarget Alerte entity);
}
