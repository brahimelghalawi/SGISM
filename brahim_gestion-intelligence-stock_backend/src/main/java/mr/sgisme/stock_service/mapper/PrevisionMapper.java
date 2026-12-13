package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.PrevisionRequest;
import mr.sgisme.stock_service.dto.PrevisionResponse;
import mr.sgisme.stock_service.entity.Prevision;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface PrevisionMapper {

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "article.id", source = "articleId")
    Prevision toEntity(PrevisionRequest request);

    @Mapping(target = "articleId", source = "article.id")
    @Mapping(target = "articleDesignation", source = "article.designation")
    PrevisionResponse toResponse(Prevision entity);

    List<PrevisionResponse> toResponseList(List<Prevision> entities);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "article.id", source = "articleId")
    // L'entreprise de rattachement n'est JAMAIS modifiable depuis le client : elle est
    // fixée par le contexte à la création et reste immuable en édition (pas de réassignation).
    @Mapping(target = "entrepriseId", ignore = true)
    void update(PrevisionRequest request, @MappingTarget Prevision entity);
}
