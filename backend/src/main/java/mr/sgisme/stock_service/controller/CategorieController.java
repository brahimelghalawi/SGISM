package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.CategorieRequest;
import mr.sgisme.stock_service.dto.CategorieResponse;
import mr.sgisme.stock_service.security.CanManageBusiness;
import mr.sgisme.stock_service.security.CanReadBusiness;
import mr.sgisme.stock_service.service.CategorieService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/categories")
@RequiredArgsConstructor
@Tag(name = "Categories", description = "Gestion des catégories d'articles")
public class CategorieController {

    private final CategorieService service;

    @GetMapping
    @CanReadBusiness
    public List<CategorieResponse> findAll() {
        return service.findAll();
    }

    @GetMapping("/{id}")
    @CanReadBusiness
    public CategorieResponse findById(@PathVariable Long id) {
        return service.findById(id);
    }

    @PostMapping
    @CanManageBusiness
    public ResponseEntity<CategorieResponse> create(@Valid @RequestBody CategorieRequest request) {
        return new ResponseEntity<>(service.create(request), HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    @CanManageBusiness
    public CategorieResponse update(@PathVariable Long id, @Valid @RequestBody CategorieRequest request) {
        return service.update(id, request);
    }

    @DeleteMapping("/{id}")
    @CanManageBusiness
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.noContent().build();
    }
}
