package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.MouvementStockRequest;
import mr.sgisme.stock_service.dto.MouvementStockResponse;
import mr.sgisme.stock_service.entity.MouvementStock;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface MouvementStockMapper {

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "article.id", source = "articleId")
    @Mapping(target = "entrepot.id", source = "entrepotId")
    // L'entrepôt de destination est résolu en référence managée dans le service
    // (uniquement pour les TRANSFERT), comme l'utilisateur.
    @Mapping(target = "entrepotDestination", ignore = true)
    // L'utilisateur est résolu en référence managée dans le service (cf. create),
    // pour éviter un TransientObjectException sur une instance non persistée.
    @Mapping(target = "utilisateur", ignore = true)
    MouvementStock toEntity(MouvementStockRequest request);

    @Mapping(target = "articleId", source = "article.id")
    @Mapping(target = "articleDesignation", source = "article.designation")
    @Mapping(target = "entrepotId", source = "entrepot.id")
    @Mapping(target = "entrepotNom", source = "entrepot.nom")
    @Mapping(target = "entrepotDestinationId", source = "entrepotDestination.id")
    @Mapping(target = "entrepotDestinationNom", source = "entrepotDestination.nom")
    @Mapping(target = "utilisateurId", source = "utilisateur.id")
    MouvementStockResponse toResponse(MouvementStock entity);

    List<MouvementStockResponse> toResponseList(List<MouvementStock> entities);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "article.id", source = "articleId")
    @Mapping(target = "entrepot.id", source = "entrepotId")
    @Mapping(target = "entrepotDestination", ignore = true)
    @Mapping(target = "utilisateur", ignore = true)
    // L'entreprise de rattachement n'est JAMAIS modifiable depuis le client : elle est
    // fixée par le contexte à la création et reste immuable en édition (pas de réassignation).
    @Mapping(target = "entrepriseId", ignore = true)
    void update(MouvementStockRequest request, @MappingTarget MouvementStock entity);
}
