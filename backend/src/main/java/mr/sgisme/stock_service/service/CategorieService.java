package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.CategorieRequest;
import mr.sgisme.stock_service.dto.CategorieResponse;

import java.util.List;

public interface CategorieService {
    List<CategorieResponse> findAll();
    CategorieResponse findById(Long id);
    CategorieResponse create(CategorieRequest request);
    CategorieResponse update(Long id, CategorieRequest request);
    void delete(Long id);
}
