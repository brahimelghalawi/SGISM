package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.EntrepriseRequest;
import mr.sgisme.stock_service.dto.EntrepriseResponse;
import mr.sgisme.stock_service.enums.StatutEntreprise;

import java.util.List;

public interface EntrepriseService {
    List<EntrepriseResponse> findAll();
    EntrepriseResponse findById(Long id);
    EntrepriseResponse create(EntrepriseRequest request);
    EntrepriseResponse update(Long id, EntrepriseRequest request);
    /** Active ou désactive une entreprise (toggle de statut). */
    EntrepriseResponse setStatut(Long id, StatutEntreprise statut);
    void delete(Long id);
}
