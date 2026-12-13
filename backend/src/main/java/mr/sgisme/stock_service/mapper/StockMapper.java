package mr.sgisme.stock_service.mapper;

import mr.sgisme.stock_service.dto.StockRequest;
import mr.sgisme.stock_service.dto.StockResponse;
import mr.sgisme.stock_service.entity.Stock;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

import java.util.List;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface StockMapper {

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "article.id", source = "articleId")
    @Mapping(target = "entrepot.id", source = "entrepotId")
    Stock toEntity(StockRequest request);

    @Mapping(target = "articleId", source = "article.id")
    @Mapping(target = "articleDesignation", source = "article.designation")
    @Mapping(target = "entrepotId", source = "entrepot.id")
    @Mapping(target = "entrepotNom", source = "entrepot.nom")
    StockResponse toResponse(Stock entity);

    List<StockResponse> toResponseList(List<Stock> entities);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "article.id", source = "articleId")
    @Mapping(target = "entrepot.id", source = "entrepotId")
    void update(StockRequest request, @MappingTarget Stock entity);
}
