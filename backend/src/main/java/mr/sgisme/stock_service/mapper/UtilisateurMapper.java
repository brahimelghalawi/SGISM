package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.UtilisateurRequest;
import mr.sgisme.stock_service.dto.UtilisateurResponse;
import mr.sgisme.stock_service.entity.Utilisateur;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface UtilisateurMapper {

    @Mapping(target = "id", ignore = true)
    Utilisateur toEntity(UtilisateurRequest request);

    UtilisateurResponse toResponse(Utilisateur entity);

    List<UtilisateurResponse> toResponseList(List<Utilisateur> entities);

    @Mapping(target = "id", ignore = true)
    void update(UtilisateurRequest request, @MappingTarget Utilisateur entity);
}
