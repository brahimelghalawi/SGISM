package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.InventaireRequest;
import mr.sgisme.stock_service.dto.InventaireResponse;
import mr.sgisme.stock_service.entity.Inventaire;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface InventaireMapper {

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "entrepot.id", source = "entrepotId")
    @Mapping(target = "utilisateur.id", source = "utilisateurId")
    Inventaire toEntity(InventaireRequest request);

    @Mapping(target = "entrepotId", source = "entrepot.id")
    @Mapping(target = "entrepotNom", source = "entrepot.nom")
    @Mapping(target = "utilisateurId", source = "utilisateur.id")
    InventaireResponse toResponse(Inventaire entity);

    List<InventaireResponse> toResponseList(List<Inventaire> entities);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "entrepot.id", source = "entrepotId")
    @Mapping(target = "utilisateur.id", source = "utilisateurId")
    // L'entreprise de rattachement n'est JAMAIS modifiable depuis le client : elle est
    // fixée par le contexte à la création et reste immuable en édition (pas de réassignation).
    @Mapping(target = "entrepriseId", ignore = true)
    void update(InventaireRequest request, @MappingTarget Inventaire entity);
}
