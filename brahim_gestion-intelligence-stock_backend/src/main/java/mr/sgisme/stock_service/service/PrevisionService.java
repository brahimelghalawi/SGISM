package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.PrevisionArticleResponse;
import mr.sgisme.stock_service.dto.PrevisionRequest;
import mr.sgisme.stock_service.dto.PrevisionResponse;
import mr.sgisme.stock_service.dto.PrevisionResumeResponse;

import java.util.List;

public interface PrevisionService {
    List<PrevisionResponse> findAll();
    PrevisionResponse findById(Long id);
    PrevisionResponse create(PrevisionRequest request);
    PrevisionResponse update(Long id, PrevisionRequest request);
    void delete(Long id);

    /**
     * Calcule à la volée la prévision de consommation d'un article à partir de
     * l'historique de ses SORTIES.
     *
     * @param articleId article ciblé
     * @param jours     taille de la fenêtre d'analyse en jours ({@code null} -> 90 par défaut)
     */
    PrevisionArticleResponse calculerPourArticle(Long articleId, Integer jours);

    /**
     * Résumé des prévisions pour TOUS les articles de l'entreprise courante,
     * pour alimenter un tableau "articles à risque".
     *
     * @param jours taille de la fenêtre d'analyse en jours ({@code null} -> 90 par défaut)
     */
    List<PrevisionResumeResponse> calculerResume(Integer jours);
}
