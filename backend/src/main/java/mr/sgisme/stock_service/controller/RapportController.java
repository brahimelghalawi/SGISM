package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.ArticleSousSeuilPoint;
import mr.sgisme.stock_service.dto.MouvementJourPoint;
import mr.sgisme.stock_service.dto.MouvementTypePoint;
import mr.sgisme.stock_service.dto.RapportSyntheseResponse;
import mr.sgisme.stock_service.dto.TopArticlePoint;
import mr.sgisme.stock_service.dto.ValeurCategoriePoint;
import mr.sgisme.stock_service.security.CanReadBusiness;
import mr.sgisme.stock_service.service.RapportService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * Endpoints d'agrégation pour les rapports & graphiques. Toutes les données sont
 * calculées côté backend (requêtes GROUP BY) et filtrées par l'entreprise du
 * contexte. Le SUPER_ADMIN n'a pas d'accès métier -> réponses vides/zéro.
 */
@RestController
@RequestMapping("/api/rapports")
@RequiredArgsConstructor
@CanReadBusiness // Rapports = consultation/pilotage : tous les rôles métier (dont DECIDEUR).
@Tag(name = "Rapports", description = "Agrégations pour rapports & graphiques (séries prêtes à tracer)")
public class RapportController {

    private final RapportService service;

    @GetMapping("/synthese")
    @Operation(summary = "Vue d'ensemble chiffrée (KPI) de l'entreprise courante")
    public RapportSyntheseResponse synthese() {
        return service.synthese();
    }

    @GetMapping("/mouvements-par-jour")
    @Operation(summary = "Série temporelle des entrées/sorties par jour (courbe/barres)")
    public List<MouvementJourPoint> mouvementsParJour(@RequestParam(required = false) Integer jours) {
        return service.mouvementsParJour(jours);
    }

    @GetMapping("/mouvements-par-type")
    @Operation(summary = "Répartition des mouvements par type (camembert/donut)")
    public List<MouvementTypePoint> mouvementsParType(@RequestParam(required = false) Integer jours) {
        return service.mouvementsParType(jours);
    }

    @GetMapping("/top-articles")
    @Operation(summary = "Top des articles les plus actifs (barres horizontales)")
    public List<TopArticlePoint> topArticles(
            @RequestParam(required = false, defaultValue = "mouvements") String critere,
            @RequestParam(required = false) Integer jours,
            @RequestParam(required = false) Integer limit) {
        return service.topArticles(critere, jours, limit);
    }

    @GetMapping("/valeur-stock-par-categorie")
    @Operation(summary = "Répartition de la valeur du stock par catégorie (donut/barres)")
    public List<ValeurCategoriePoint> valeurStockParCategorie() {
        return service.valeurStockParCategorie();
    }

    @GetMapping("/articles-sous-seuil")
    @Operation(summary = "Articles sous le seuil mini, triés par criticité (à réapprovisionner)")
    public List<ArticleSousSeuilPoint> articlesSousSeuil() {
        return service.articlesSousSeuil();
    }
}
