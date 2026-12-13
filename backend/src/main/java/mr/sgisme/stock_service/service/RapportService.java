package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.ArticleSousSeuilPoint;
import mr.sgisme.stock_service.dto.MouvementJourPoint;
import mr.sgisme.stock_service.dto.MouvementTypePoint;
import mr.sgisme.stock_service.dto.RapportSyntheseResponse;
import mr.sgisme.stock_service.dto.TopArticlePoint;
import mr.sgisme.stock_service.dto.ValeurCategoriePoint;

import java.util.List;

/**
 * Endpoints d'agrégation pour les rapports & graphiques de l'entreprise courante.
 * Tous les calculs sont faits côté backend (requêtes GROUP BY) et filtrés par
 * l'entreprise du contexte. Le SUPER_ADMIN n'a pas d'accès métier -> résultats vides/zéro.
 */
public interface RapportService {

    /** Vue d'ensemble chiffrée (KPI) de l'entreprise courante. */
    RapportSyntheseResponse synthese();

    /** Série temporelle continue des entrées/sorties par jour sur la fenêtre. */
    List<MouvementJourPoint> mouvementsParJour(Integer jours);

    /** Répartition des mouvements par type sur la fenêtre (4 types, zéros inclus). */
    List<MouvementTypePoint> mouvementsParType(Integer jours);

    /**
     * Top des articles les plus actifs.
     *
     * @param critere {@code mouvements} | {@code sorties} | {@code valeur}
     * @param jours   fenêtre d'analyse (ignorée pour le critère {@code valeur})
     * @param limit   nombre maximum d'articles
     */
    List<TopArticlePoint> topArticles(String critere, Integer jours, Integer limit);

    /** Répartition de la valeur du stock par catégorie (triée desc). */
    List<ValeurCategoriePoint> valeurStockParCategorie();

    /** Articles sous le seuil mini, triés par criticité (manque desc). */
    List<ArticleSousSeuilPoint> articlesSousSeuil();
}
