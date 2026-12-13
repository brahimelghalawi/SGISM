package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.MouvementStockRequest;
import mr.sgisme.stock_service.dto.MouvementStockResponse;
import mr.sgisme.stock_service.security.CanManageBusiness;
import mr.sgisme.stock_service.security.CanOperateBusiness;
import mr.sgisme.stock_service.security.CanReadBusiness;
import mr.sgisme.stock_service.service.MouvementStockService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/mouvements")
@RequiredArgsConstructor
@Tag(name = "Mouvements de stock", description = "Entrées, sorties, transferts et ajustements")
public class MouvementStockController {

    private final MouvementStockService service;

    @GetMapping
    @CanReadBusiness
    public List<MouvementStockResponse> findAll() {
        return service.findAll();
    }

    @GetMapping("/{id}")
    @CanReadBusiness
    public MouvementStockResponse findById(@PathVariable Long id) {
        return service.findById(id);
    }

    // Création = acte d'exécution : le MAGASINIER enregistre les entrées/sorties/transferts.
    @PostMapping
    @CanOperateBusiness
    public ResponseEntity<MouvementStockResponse> create(@Valid @RequestBody MouvementStockRequest request) {
        return new ResponseEntity<>(service.create(request), HttpStatus.CREATED);
    }

    // Éditer / supprimer un mouvement d'historique est sensible -> gestionnaires uniquement.
    @PutMapping("/{id}")
    @CanManageBusiness
    public MouvementStockResponse update(@PathVariable Long id, @Valid @RequestBody MouvementStockRequest request) {
        return service.update(id, request);
    }

    @DeleteMapping("/{id}")
    @CanManageBusiness
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.noContent().build();
    }
}
