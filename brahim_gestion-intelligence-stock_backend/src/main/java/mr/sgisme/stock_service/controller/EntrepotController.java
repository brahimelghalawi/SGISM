package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.EntrepotRequest;
import mr.sgisme.stock_service.dto.EntrepotResponse;
import mr.sgisme.stock_service.security.CanManageBusiness;
import mr.sgisme.stock_service.security.CanReadBusiness;
import mr.sgisme.stock_service.service.EntrepotService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/entrepots")
@RequiredArgsConstructor
@Tag(name = "Entrepots", description = "Gestion des entrepôts")
public class EntrepotController {

    private final EntrepotService service;

    @GetMapping
    @CanReadBusiness
    public List<EntrepotResponse> findAll() {
        return service.findAll();
    }

    @GetMapping("/{id}")
    @CanReadBusiness
    public EntrepotResponse findById(@PathVariable Long id) {
        return service.findById(id);
    }

    @PostMapping
    @CanManageBusiness
    public ResponseEntity<EntrepotResponse> create(@Valid @RequestBody EntrepotRequest request) {
        return new ResponseEntity<>(service.create(request), HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    @CanManageBusiness
    public EntrepotResponse update(@PathVariable Long id, @Valid @RequestBody EntrepotRequest request) {
        return service.update(id, request);
    }

    @DeleteMapping("/{id}")
    @CanManageBusiness
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.noContent().build();
    }
}
