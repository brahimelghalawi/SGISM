package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.AlerteRequest;
import mr.sgisme.stock_service.dto.AlerteResponse;
import mr.sgisme.stock_service.entity.Article;

import java.util.List;

public interface AlerteService {
    List<AlerteResponse> findAll();
    AlerteResponse findById(Long id);
    AlerteResponse create(AlerteRequest request);
    AlerteResponse update(Long id, AlerteRequest request);
    void delete(Long id);

    /** Passe une alerte au statut LUE (PUT /api/alertes/{id}/lire). */
    AlerteResponse marquerCommeLue(Long id);

    /**
     * Évalue automatiquement l'alerte de seuil d'un article : crée une alerte NON_LUE
     * si le stock total (tous entrepôts) est <= seuilMin et qu'aucune n'existe déjà,
     * met à jour l'existante sinon, et résout l'alerte (LUE) si le stock repasse au-dessus.
     */
    void evaluerAlerte(Article article);
}
