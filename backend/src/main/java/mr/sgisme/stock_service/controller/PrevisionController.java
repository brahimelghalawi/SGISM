package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.PrevisionArticleResponse;
import mr.sgisme.stock_service.dto.PrevisionRequest;
import mr.sgisme.stock_service.dto.PrevisionResponse;
import mr.sgisme.stock_service.dto.PrevisionResumeResponse;
import mr.sgisme.stock_service.security.CanManageBusiness;
import mr.sgisme.stock_service.security.CanReadBusiness;
import mr.sgisme.stock_service.service.PrevisionService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/previsions")
@RequiredArgsConstructor
@Tag(name = "Previsions", description = "Prévisions de consommation et réapprovisionnement")
public class PrevisionController {

    private final PrevisionService service;

    /**
     * Prévision calculée à la volée pour un article, à partir de l'historique de ses SORTIES.
     *
     * @param jours fenêtre d'analyse en jours (optionnel, 90 par défaut)
     */
    @GetMapping("/article/{articleId}")
    @CanReadBusiness
    @Operation(summary = "Prévision de consommation/rupture d'un article (calcul à la volée)")
    public PrevisionArticleResponse previsionArticle(@PathVariable Long articleId,
                                                     @RequestParam(required = false) Integer jours) {
        return service.calculerPourArticle(articleId, jours);
    }

    /**
     * Résumé des prévisions de TOUS les articles de l'entreprise courante (tableau "à risque").
     *
     * @param jours fenêtre d'analyse en jours (optionnel, 90 par défaut)
     */
    @GetMapping("/resume")
    @CanReadBusiness
    @Operation(summary = "Résumé des prévisions de tous les articles de l'entreprise")
    public List<PrevisionResumeResponse> resume(@RequestParam(required = false) Integer jours) {
        return service.calculerResume(jours);
    }

    @GetMapping
    @CanReadBusiness
    public List<PrevisionResponse> findAll() {
        return service.findAll();
    }

    @GetMapping("/{id}")
    @CanReadBusiness
    public PrevisionResponse findById(@PathVariable Long id) {
        return service.findById(id);
    }

    @PostMapping
    @CanManageBusiness
    public ResponseEntity<PrevisionResponse> create(@Valid @RequestBody PrevisionRequest request) {
        return new ResponseEntity<>(service.create(request), HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    @CanManageBusiness
    public PrevisionResponse update(@PathVariable Long id, @Valid @RequestBody PrevisionRequest request) {
        return service.update(id, request);
    }

    @DeleteMapping("/{id}")
    @CanManageBusiness
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.noContent().build();
    }
}
