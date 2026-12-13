package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.LigneInventaireRequest;
import mr.sgisme.stock_service.dto.LigneInventaireResponse;

import java.util.List;

public interface LigneInventaireService {
    List<LigneInventaireResponse> findAll();
    LigneInventaireResponse findById(Long id);
    LigneInventaireResponse create(LigneInventaireRequest request);
    LigneInventaireResponse update(Long id, LigneInventaireRequest request);
    void delete(Long id);
}
