package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.Stock;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@Repository
public interface StockRepository extends JpaRepository<Stock, Long> {
    List<Stock> findByArticleId(Long articleId);

    /**
     * Somme des quantités de toutes les lignes de stock d'un article
     * (tous entrepôts confondus). Sert au calcul du stock total pour les
     * alertes de seuil. Renvoie 0 si l'article n'a aucune ligne de stock.
     */
    @Query("select coalesce(sum(s.quantite), 0) from Stock s where s.article.id = :articleId")
    int sumQuantiteByArticleId(@Param("articleId") Long articleId);

    List<Stock> findByEntrepotId(Long entrepotId);

    Optional<Stock> findByArticleIdAndEntrepotId(Long articleId, Long entrepotId);

    /** Stocks dont l'article appartient à l'entreprise donnée (filtrage multi-entreprise). */
    List<Stock> findByArticle_EntrepriseId(Long entrepriseId);

    void deleteByArticleId(Long articleId);

    /**
     * Suppression en masse des lignes de stock d'une entreprise (cascade).
     * Stock ne porte pas {@code entreprise_id} : on cible via l'article. On compare
     * la clé étrangère {@code s.article.id} (pas de jointure implicite) à la liste
     * des articles de l'entreprise.
     */
    @Modifying
    @Query("delete from Stock s where s.article.id in " +
            "(select a.id from Article a where a.entrepriseId = :entrepriseId)")
    void deleteByEntrepriseId(@Param("entrepriseId") Long entrepriseId);

    // =====================================================================
    //  Agrégations valeur de stock pour les rapports (/api/rapports).
    //  Filtre entreprise optionnel : :eid null -> pas de restriction.
    // =====================================================================

    /** Valeur monétaire totale du stock de l'entreprise : somme(quantite × prixUnitaire). */
    @Query("select coalesce(sum(s.quantite * a.prixUnitaire), 0) " +
            "from Stock s join s.article a " +
            "where (:eid is null or a.entrepriseId = :eid)")
    BigDecimal valeurStockTotale(@Param("eid") Long eid);

    /**
     * Valeur du stock agrégée par catégorie (catégorie nullable -> "Sans catégorie") :
     * {@code [categorieId, categorieNom, valeur]}. Seules les catégories ayant du
     * stock valorisé apparaissent (les valeurs nulles ne contribuent pas à un donut).
     */
    @Query("select c.id, c.nom, coalesce(sum(s.quantite * a.prixUnitaire), 0) " +
            "from Stock s join s.article a left join a.categorie c " +
            "where (:eid is null or a.entrepriseId = :eid) " +
            "group by c.id, c.nom")
    List<Object[]> valeurStockParCategorie(@Param("eid") Long eid);

    /**
     * Top des articles par VALEUR de stock :
     * {@code [articleId, designation, valeur]}, triés desc.
     */
    @Query("select a.id, a.designation, coalesce(sum(s.quantite * a.prixUnitaire), 0) " +
            "from Stock s join s.article a " +
            "where (:eid is null or a.entrepriseId = :eid) " +
            "group by a.id, a.designation " +
            "order by sum(s.quantite * a.prixUnitaire) desc")
    List<Object[]> topArticlesParValeur(@Param("eid") Long eid, Pageable pageable);
}
