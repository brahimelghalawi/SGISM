package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.EntrepotRequest;
import mr.sgisme.stock_service.dto.EntrepotResponse;
import mr.sgisme.stock_service.entity.Entrepot;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface EntrepotMapper {

    @Mapping(target = "id", ignore = true)
    Entrepot toEntity(EntrepotRequest request);

    EntrepotResponse toResponse(Entrepot entity);

    List<EntrepotResponse> toResponseList(List<Entrepot> entities);

    @Mapping(target = "id", ignore = true)
    // L'entreprise de rattachement n'est JAMAIS modifiable depuis le client : elle
    // est fixée par le contexte du user connecté à la création et reste immuable
    // en édition (on ignore donc toute valeur envoyée -> pas de réassignation).
    @Mapping(target = "entrepriseId", ignore = true)
    void update(EntrepotRequest request, @MappingTarget Entrepot entity);
}
