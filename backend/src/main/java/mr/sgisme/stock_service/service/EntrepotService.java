package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.EntrepotRequest;
import mr.sgisme.stock_service.dto.EntrepotResponse;

import java.util.List;

public interface EntrepotService {
    List<EntrepotResponse> findAll();
    EntrepotResponse findById(Long id);
    EntrepotResponse create(EntrepotRequest request);
    EntrepotResponse update(Long id, EntrepotRequest request);
    void delete(Long id);
}
