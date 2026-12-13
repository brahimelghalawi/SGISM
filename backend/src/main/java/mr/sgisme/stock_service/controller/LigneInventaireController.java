package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.LigneInventaireRequest;
import mr.sgisme.stock_service.dto.LigneInventaireResponse;
import mr.sgisme.stock_service.security.CanManageBusiness;
import mr.sgisme.stock_service.security.CanOperateBusiness;
import mr.sgisme.stock_service.security.CanReadBusiness;
import mr.sgisme.stock_service.service.LigneInventaireService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/lignes-inventaire")
@RequiredArgsConstructor
@Tag(name = "Lignes d'inventaire", description = "Lignes de comptage des inventaires")
public class LigneInventaireController {

    private final LigneInventaireService service;

    @GetMapping
    @CanReadBusiness
    public List<LigneInventaireResponse> findAll() {
        return service.findAll();
    }

    @GetMapping("/{id}")
    @CanReadBusiness
    public LigneInventaireResponse findById(@PathVariable Long id) {
        return service.findById(id);
    }

    @PostMapping
    @CanOperateBusiness
    public ResponseEntity<LigneInventaireResponse> create(@Valid @RequestBody LigneInventaireRequest request) {
        return new ResponseEntity<>(service.create(request), HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    @CanOperateBusiness
    public LigneInventaireResponse update(@PathVariable Long id, @Valid @RequestBody LigneInventaireRequest request) {
        return service.update(id, request);
    }

    @DeleteMapping("/{id}")
    @CanManageBusiness
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.noContent().build();
    }
}
