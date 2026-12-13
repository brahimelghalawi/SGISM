package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.UtilisateurRequest;
import mr.sgisme.stock_service.dto.UtilisateurResponse;

import java.util.List;

public interface UtilisateurService {
    List<UtilisateurResponse> findAll();
    UtilisateurResponse findById(Long id);
    UtilisateurResponse create(UtilisateurRequest request);
    UtilisateurResponse update(Long id, UtilisateurRequest request);
    void delete(Long id);
}
