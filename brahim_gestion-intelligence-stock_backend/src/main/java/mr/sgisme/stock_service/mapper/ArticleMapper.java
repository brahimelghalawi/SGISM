package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.ArticleRequest;
import mr.sgisme.stock_service.dto.ArticleResponse;
import mr.sgisme.stock_service.entity.Article;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface ArticleMapper {

    @Mapping(target = "id", ignore = true)
    // La catégorie est résolue en référence managée dans le service (évite un
    // TransientObjectException quand categorieId est nul ou lors du flush du stock).
    @Mapping(target = "categorie", ignore = true)
    Article toEntity(ArticleRequest request);

    @Mapping(target = "categorieId", source = "categorie.id")
    @Mapping(target = "categorieNom", source = "categorie.nom")
    ArticleResponse toResponse(Article entity);

    List<ArticleResponse> toResponseList(List<Article> entities);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "categorie", ignore = true)
    // L'entreprise de rattachement n'est JAMAIS modifiable depuis le client : elle
    // est fixée par le contexte du user connecté à la création et reste immuable
    // en édition (on ignore donc toute valeur envoyée -> pas de réassignation).
    @Mapping(target = "entrepriseId", ignore = true)
    void update(ArticleRequest request, @MappingTarget Article entity);
}
