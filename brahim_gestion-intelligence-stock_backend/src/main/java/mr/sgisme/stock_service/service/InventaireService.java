package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.AjoutLigneRequest;
import mr.sgisme.stock_service.dto.ClotureInventaireResponse;
import mr.sgisme.stock_service.dto.DemarrerInventaireRequest;
import mr.sgisme.stock_service.dto.InventaireRequest;
import mr.sgisme.stock_service.dto.InventaireResponse;
import mr.sgisme.stock_service.dto.LigneInventaireResponse;
import mr.sgisme.stock_service.dto.SaisieLigneRequest;

import java.util.List;

public interface InventaireService {
    List<InventaireResponse> findAll();
    InventaireResponse findById(Long id);
    InventaireResponse create(InventaireRequest request);
    InventaireResponse update(Long id, InventaireRequest request);
    void delete(Long id);

    // ----- Logique métier de l'inventaire (comptage physique) -----

    /** Démarre une session de comptage et pré-remplit les lignes depuis le stock de l'entrepôt. */
    InventaireResponse demarrer(DemarrerInventaireRequest request);

    /** Saisit/met à jour la quantité physique d'une ligne et recalcule l'écart (inventaire EN_COURS). */
    LigneInventaireResponse saisirLigne(Long inventaireId, Long ligneId, SaisieLigneRequest request);

    /** Ajoute une ligne pour un article non listé au démarrage (quantiteTheorique = 0). */
    LigneInventaireResponse ajouterLigne(Long inventaireId, AjoutLigneRequest request);

    /** Clôture l'inventaire : applique les ajustements de stock des lignes en écart et passe à CLOTURE. */
    ClotureInventaireResponse cloturer(Long id);
}
