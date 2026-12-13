package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.EntrepriseRequest;
import mr.sgisme.stock_service.dto.EntrepriseResponse;
import mr.sgisme.stock_service.entity.Entreprise;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.NullValuePropertyMappingStrategy;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE,
        // En mise à jour, une propriété absente (null) de la requête NE doit PAS
        // écraser la valeur existante : protège notamment le statut (actif/inactif)
        // et la date de création quand le formulaire n'envoie qu'une partie des champs.
        nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
public interface EntrepriseMapper {

    @Mapping(target = "id", ignore = true)
    Entreprise toEntity(EntrepriseRequest request);

    EntrepriseResponse toResponse(Entreprise entity);

    List<EntrepriseResponse> toResponseList(List<Entreprise> entities);

    @Mapping(target = "id", ignore = true)
    void update(EntrepriseRequest request, @MappingTarget Entreprise entity);
}
