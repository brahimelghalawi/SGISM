package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.EntrepriseRequest;
import mr.sgisme.stock_service.dto.EntrepriseResponse;
import mr.sgisme.stock_service.enums.StatutEntreprise;
import mr.sgisme.stock_service.security.IsSuperAdmin;
import mr.sgisme.stock_service.service.EntrepriseService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/entreprises")
@RequiredArgsConstructor
@Tag(name = "Entreprises", description = "Gestion des entreprises (tenants)")
public class EntrepriseController {

    private final EntrepriseService service;

    // Lecture : tout utilisateur authentifié. Le résultat est déjà cloisonné en phase 1
    // (un non super-admin ne voit / n'obtient que SA propre entreprise ; 404 sinon).
    @GetMapping
    public List<EntrepriseResponse> findAll() {
        return service.findAll();
    }

    @GetMapping("/{id}")
    public EntrepriseResponse findById(@PathVariable Long id) {
        return service.findById(id);
    }

    // Création d'un tenant = acte plateforme -> SUPER_ADMIN uniquement.
    @PostMapping
    @IsSuperAdmin
    public ResponseEntity<EntrepriseResponse> create(@Valid @RequestBody EntrepriseRequest request) {
        return new ResponseEntity<>(service.create(request), HttpStatus.CREATED);
    }

    // Édition : le SUPER_ADMIN (n'importe quelle entreprise) ou un ADMIN (la sienne, scoping phase 1).
    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','ADMIN')")
    public EntrepriseResponse update(@PathVariable Long id, @Valid @RequestBody EntrepriseRequest request) {
        return service.update(id, request);
    }

    /** Active une entreprise (statut = ACTIVE). */
    @PatchMapping("/{id}/activer")
    @IsSuperAdmin
    public EntrepriseResponse activer(@PathVariable Long id) {
        return service.setStatut(id, StatutEntreprise.ACTIVE);
    }

    /** Désactive une entreprise (statut = INACTIVE). */
    @PatchMapping("/{id}/desactiver")
    @IsSuperAdmin
    public EntrepriseResponse desactiver(@PathVariable Long id) {
        return service.setStatut(id, StatutEntreprise.INACTIVE);
    }

    /**
     * Suppression DÉFINITIVE d'une entreprise et de toutes ses données associées.
     * Réservé au SUPER_ADMIN (403 sinon), 404 si l'entreprise est introuvable.
     * Renvoie 200 + message de confirmation.
     */
    @DeleteMapping("/{id}")
    @IsSuperAdmin
    public ResponseEntity<Map<String, String>> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.ok(Map.of("message", "Entreprise supprimée."));
    }
}
