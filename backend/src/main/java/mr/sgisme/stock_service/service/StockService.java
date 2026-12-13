package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.StockRequest;
import mr.sgisme.stock_service.dto.StockResponse;

import java.util.List;

public interface StockService {
    List<StockResponse> findAll();
    StockResponse findById(Long id);
    StockResponse create(StockRequest request);
    StockResponse update(Long id, StockRequest request);
    void delete(Long id);
}
