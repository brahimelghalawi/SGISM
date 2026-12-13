package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.MouvementStock;
import mr.sgisme.stock_service.enums.TypeMouvement;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;

@Repository
public interface MouvementStockRepository extends JpaRepository<MouvementStock, Long> {
    List<MouvementStock> findByEntrepriseId(Long entrepriseId);

    List<MouvementStock> findByArticleId(Long articleId);

    void deleteByArticleId(Long articleId);

    /** Un utilisateur a-t-il un historique de mouvements ? (garde-fou suppression user). */
    boolean existsByUtilisateurId(Long utilisateurId);

    /** Suppression en masse des mouvements de stock d'une entreprise (cascade). */
    @Modifying
    @Query("delete from MouvementStock m where m.entrepriseId = :entrepriseId")
    void deleteByEntrepriseId(@Param("entrepriseId") Long entrepriseId);

    /**
     * Mouvements d'un article d'un type donné, sur la fenêtre {@code [since, maintenant]},
     * triés par date croissante. Sert au calcul de prévision (type = SORTIE).
     * <p>Le filtre entreprise est optionnel : {@code entrepriseId = null} -> pas de filtre
     * (cas appel non authentifié / Swagger permissif), sinon on restreint à l'entreprise.
     */
    @Query("select m from MouvementStock m " +
            "where m.article.id = :articleId " +
            "and m.type = :type " +
            "and (:entrepriseId is null or m.entrepriseId = :entrepriseId) " +
            "and m.dateMouvement >= :since " +
            "order by m.dateMouvement asc")
    List<MouvementStock> findSortiesPourPrevision(@Param("articleId") Long articleId,
                                                  @Param("type") TypeMouvement type,
                                                  @Param("entrepriseId") Long entrepriseId,
                                                  @Param("since") LocalDateTime since);

    /**
     * Plus grande référence existante pour une entreprise et un préfixe donné
     * (ex. {@code "MVT-2026-"}). Sert à générer la prochaine séquence (max+1) du
     * numéro de référence d'un mouvement. Comme les séquences sont zéro-paddées
     * sur 4 chiffres, l'ordre lexicographique correspond à l'ordre numérique.
     * <p>Le filtre entreprise est optionnel : {@code entrepriseId = null} -> pas de
     * filtre (cas appel non authentifié / Swagger permissif).
     */
    @Query("select max(m.reference) from MouvementStock m " +
            "where (:entrepriseId is null or m.entrepriseId = :entrepriseId) " +
            "and m.reference like concat(:prefix, '%')")
    String findMaxReference(@Param("entrepriseId") Long entrepriseId,
                            @Param("prefix") String prefix);

    // =====================================================================
    //  Agrégations pour les rapports (/api/rapports). Filtre entreprise
    //  optionnel : :eid null -> pas de restriction (Swagger permissif).
    // =====================================================================

    /** Nombre de mouvements de l'entreprise depuis {@code since} (KPI synthèse). */
    @Query("select count(m) from MouvementStock m " +
            "where (:eid is null or m.entrepriseId = :eid) and m.dateMouvement >= :since")
    long countDepuis(@Param("eid") Long eid, @Param("since") LocalDateTime since);

    /**
     * Comptes et quantités par jour ET par type, sur la fenêtre {@code [since, ...]},
     * pour les types demandés (ENTREE/SORTIE). Une ligne par (jour, type) :
     * {@code [année, mois, jour, type, nombre, quantiteTotale]}. La série continue
     * (jours sans mouvement à zéro) est reconstituée côté service.
     */
    @Query("select year(m.dateMouvement), month(m.dateMouvement), day(m.dateMouvement), " +
            "m.type, count(m), coalesce(sum(m.quantite), 0) " +
            "from MouvementStock m " +
            "where (:eid is null or m.entrepriseId = :eid) " +
            "and m.dateMouvement >= :since and m.type in :types " +
            "group by year(m.dateMouvement), month(m.dateMouvement), day(m.dateMouvement), m.type")
    List<Object[]> aggregateParJourEtType(@Param("eid") Long eid,
                                          @Param("since") LocalDateTime since,
                                          @Param("types") Collection<TypeMouvement> types);

    /**
     * Répartition par type sur la fenêtre : une ligne par type présent,
     * {@code [type, nombre, quantiteTotale]}. Les types absents (zéro) sont
     * complétés côté service.
     */
    @Query("select m.type, count(m), coalesce(sum(m.quantite), 0) " +
            "from MouvementStock m " +
            "where (:eid is null or m.entrepriseId = :eid) and m.dateMouvement >= :since " +
            "group by m.type")
    List<Object[]> aggregateParType(@Param("eid") Long eid, @Param("since") LocalDateTime since);

    /**
     * Top des articles par NOMBRE de mouvements sur la fenêtre :
     * {@code [articleId, designation, nombreMouvements]}, triés desc.
     */
    @Query("select a.id, a.designation, count(m) " +
            "from MouvementStock m join m.article a " +
            "where (:eid is null or m.entrepriseId = :eid) and m.dateMouvement >= :since " +
            "group by a.id, a.designation " +
            "order by count(m) desc")
    List<Object[]> topArticlesParMouvements(@Param("eid") Long eid,
                                            @Param("since") LocalDateTime since,
                                            Pageable pageable);

    /**
     * Top des articles par QUANTITÉ sortie sur la fenêtre :
     * {@code [articleId, designation, quantiteSortie]}, triés desc.
     */
    @Query("select a.id, a.designation, coalesce(sum(m.quantite), 0) " +
            "from MouvementStock m join m.article a " +
            "where (:eid is null or m.entrepriseId = :eid) " +
            "and m.type = :type and m.dateMouvement >= :since " +
            "group by a.id, a.designation " +
            "order by sum(m.quantite) desc")
    List<Object[]> topArticlesParSorties(@Param("eid") Long eid,
                                         @Param("type") TypeMouvement type,
                                         @Param("since") LocalDateTime since,
                                         Pageable pageable);
}
