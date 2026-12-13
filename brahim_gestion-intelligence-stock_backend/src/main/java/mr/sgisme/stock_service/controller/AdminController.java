package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.AdminStatsResponse;
import mr.sgisme.stock_service.security.IsSuperAdmin;
import mr.sgisme.stock_service.service.AdminStatsService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Endpoints de gestion de la PLATEFORME réservés au SUPER_ADMIN.
 * Ne renvoie que des données agrégées non sensibles (jamais de données métier d'une entreprise).
 */
@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
@IsSuperAdmin
@Tag(name = "Administration plateforme", description = "Statistiques globales (SUPER_ADMIN)")
public class AdminController {

    private final AdminStatsService adminStatsService;

    @GetMapping("/stats")
    public AdminStatsResponse stats() {
        return adminStatsService.getGlobalStats();
    }
}
