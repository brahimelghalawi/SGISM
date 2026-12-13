package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.MouvementStockRequest;
import mr.sgisme.stock_service.dto.MouvementStockResponse;

import java.util.List;

public interface MouvementStockService {
    List<MouvementStockResponse> findAll();
    MouvementStockResponse findById(Long id);
    MouvementStockResponse create(MouvementStockRequest request);
    MouvementStockResponse update(Long id, MouvementStockRequest request);
    void delete(Long id);
}
