package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.AjoutLigneRequest;
import mr.sgisme.stock_service.dto.ClotureInventaireResponse;
import mr.sgisme.stock_service.dto.DemarrerInventaireRequest;
import mr.sgisme.stock_service.dto.InventaireRequest;
import mr.sgisme.stock_service.dto.InventaireResponse;
import mr.sgisme.stock_service.dto.LigneInventaireResponse;
import mr.sgisme.stock_service.dto.SaisieLigneRequest;
import mr.sgisme.stock_service.security.CanManageBusiness;
import mr.sgisme.stock_service.security.CanOperateBusiness;
import mr.sgisme.stock_service.security.CanReadBusiness;
import mr.sgisme.stock_service.service.InventaireService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/inventaires")
@RequiredArgsConstructor
@Tag(name = "Inventaires", description = "Gestion des inventaires")
public class InventaireController {

    private final InventaireService service;

    @GetMapping
    @CanReadBusiness
    public List<InventaireResponse> findAll() {
        return service.findAll();
    }

    @GetMapping("/{id}")
    @CanReadBusiness
    public InventaireResponse findById(@PathVariable Long id) {
        return service.findById(id);
    }

    @PostMapping
    @CanOperateBusiness
    public ResponseEntity<InventaireResponse> create(@Valid @RequestBody InventaireRequest request) {
        return new ResponseEntity<>(service.create(request), HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    @CanOperateBusiness
    public InventaireResponse update(@PathVariable Long id, @Valid @RequestBody InventaireRequest request) {
        return service.update(id, request);
    }

    // Supprimer un inventaire est une action de gestion (pas d'exécution) -> gestionnaires.
    @DeleteMapping("/{id}")
    @CanManageBusiness
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.noContent().build();
    }

    // ----- Logique métier de l'inventaire (comptage physique) -----
    // Tout le déroulé du comptage est un acte d'exécution : accessible au MAGASINIER.

    /** Démarre un inventaire sur un entrepôt et pré-remplit les lignes depuis le stock. */
    @PostMapping("/demarrer")
    @CanOperateBusiness
    public ResponseEntity<InventaireResponse> demarrer(@Valid @RequestBody DemarrerInventaireRequest request) {
        return new ResponseEntity<>(service.demarrer(request), HttpStatus.CREATED);
    }

    /** Saisit/met à jour la quantité physique comptée d'une ligne (inventaire EN_COURS). */
    @PutMapping("/{id}/lignes/{ligneId}")
    @CanOperateBusiness
    public LigneInventaireResponse saisirLigne(@PathVariable Long id,
                                               @PathVariable Long ligneId,
                                               @Valid @RequestBody SaisieLigneRequest request) {
        return service.saisirLigne(id, ligneId, request);
    }

    /** Ajoute une ligne pour un article non listé au démarrage (quantiteTheorique = 0). */
    @PostMapping("/{id}/lignes")
    @CanOperateBusiness
    public ResponseEntity<LigneInventaireResponse> ajouterLigne(@PathVariable Long id,
                                                                @Valid @RequestBody AjoutLigneRequest request) {
        return new ResponseEntity<>(service.ajouterLigne(id, request), HttpStatus.CREATED);
    }

    /** Clôture l'inventaire : applique les ajustements de stock et passe le statut à CLOTURE. */
    @PostMapping("/{id}/cloturer")
    @CanOperateBusiness
    public ClotureInventaireResponse cloturer(@PathVariable Long id) {
        return service.cloturer(id);
    }
}
