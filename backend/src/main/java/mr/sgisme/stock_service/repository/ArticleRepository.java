package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.Article;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ArticleRepository extends JpaRepository<Article, Long> {
    List<Article> findByEntrepriseId(Long entrepriseId);

    /** Suppression en masse des articles d'une entreprise (cascade). */
    @Modifying
    @Query("delete from Article a where a.entrepriseId = :entrepriseId")
    void deleteByEntrepriseId(@Param("entrepriseId") Long entrepriseId);

    // =====================================================================
    //  Agrégations pour les rapports (/api/rapports). Filtre entreprise
    //  optionnel : :eid null -> pas de restriction (Swagger permissif).
    // =====================================================================

    /** Nombre d'articles de l'entreprise (KPI synthèse). */
    @Query("select count(a) from Article a where (:eid is null or a.entrepriseId = :eid)")
    long countParEntreprise(@Param("eid") Long eid);

    /**
     * Nombre d'articles dont le stock total est inférieur ou égal au seuil mini
     * (KPI synthèse). Le stock total est calculé par sous-requête (0 si aucune ligne).
     */
    @Query("select count(a) from Article a " +
            "where (:eid is null or a.entrepriseId = :eid) " +
            "and a.seuilMin >= (select coalesce(sum(s.quantite), 0) from Stock s where s.article = a)")
    long countSousSeuil(@Param("eid") Long eid);

    /**
     * Tous les articles de l'entreprise avec leur stock total agrégé :
     * {@code [articleId, designation, stockTotal, seuilMin]}. Le filtrage
     * "sous seuil" et le tri par criticité sont faits côté service.
     */
    @Query("select a.id, a.designation, coalesce(sum(s.quantite), 0), a.seuilMin " +
            "from Article a left join Stock s on s.article = a " +
            "where (:eid is null or a.entrepriseId = :eid) " +
            "group by a.id, a.designation, a.seuilMin")
    List<Object[]> articlesAvecStockTotal(@Param("eid") Long eid);
}
