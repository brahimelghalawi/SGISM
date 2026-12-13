package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.StockRequest;
import mr.sgisme.stock_service.dto.StockResponse;
import mr.sgisme.stock_service.security.CanManageBusiness;
import mr.sgisme.stock_service.security.CanReadBusiness;
import mr.sgisme.stock_service.service.StockService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/stocks")
@RequiredArgsConstructor
@Tag(name = "Stocks", description = "Gestion des stocks par entrepôt")
public class StockController {

    private final StockService service;

    @GetMapping
    @CanReadBusiness
    public List<StockResponse> findAll() {
        return service.findAll();
    }

    @GetMapping("/{id}")
    @CanReadBusiness
    public StockResponse findById(@PathVariable Long id) {
        return service.findById(id);
    }

    @PostMapping
    @CanManageBusiness
    public ResponseEntity<StockResponse> create(@Valid @RequestBody StockRequest request) {
        return new ResponseEntity<>(service.create(request), HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    @CanManageBusiness
    public StockResponse update(@PathVariable Long id, @Valid @RequestBody StockRequest request) {
        return service.update(id, request);
    }

    @DeleteMapping("/{id}")
    @CanManageBusiness
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.noContent().build();
    }
}
