package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.AlerteRequest;
import mr.sgisme.stock_service.dto.AlerteResponse;
import mr.sgisme.stock_service.security.CanManageBusiness;
import mr.sgisme.stock_service.security.CanOperateBusiness;
import mr.sgisme.stock_service.security.CanReadBusiness;
import mr.sgisme.stock_service.service.AlerteService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/alertes")
@RequiredArgsConstructor
@Tag(name = "Alertes", description = "Alertes de stock (seuil, rupture...)")
public class AlerteController {

    private final AlerteService service;

    @GetMapping
    @CanReadBusiness
    public List<AlerteResponse> findAll() {
        return service.findAll();
    }

    @GetMapping("/{id}")
    @CanReadBusiness
    public AlerteResponse findById(@PathVariable Long id) {
        return service.findById(id);
    }

    // Création/édition manuelle d'alertes = gestion (les alertes de seuil sont surtout auto).
    @PostMapping
    @CanManageBusiness
    public ResponseEntity<AlerteResponse> create(@Valid @RequestBody AlerteRequest request) {
        return new ResponseEntity<>(service.create(request), HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    @CanManageBusiness
    public AlerteResponse update(@PathVariable Long id, @Valid @RequestBody AlerteRequest request) {
        return service.update(id, request);
    }

    // Marquer une alerte comme lue = acte d'exécution courant -> accessible au MAGASINIER.
    @PutMapping("/{id}/lire")
    @CanOperateBusiness
    public AlerteResponse marquerCommeLue(@PathVariable Long id) {
        return service.marquerCommeLue(id);
    }

    @DeleteMapping("/{id}")
    @CanManageBusiness
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.noContent().build();
    }
}
