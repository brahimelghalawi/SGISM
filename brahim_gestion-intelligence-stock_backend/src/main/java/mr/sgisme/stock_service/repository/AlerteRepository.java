package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.Alerte;
import mr.sgisme.stock_service.enums.StatutAlerte;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AlerteRepository extends JpaRepository<Alerte, Long> {
    List<Alerte> findByEntrepriseId(Long entrepriseId);

    /** Suppression en masse des alertes d'une entreprise (cascade). */
    @Modifying
    @Query("delete from Alerte al where al.entrepriseId = :entrepriseId")
    void deleteByEntrepriseId(@Param("entrepriseId") Long entrepriseId);

    /** Première alerte d'un article dans un statut donné (ex: NON_LUE) — anti-doublon. */
    Optional<Alerte> findFirstByArticleIdAndStatut(Long articleId, StatutAlerte statut);

    /** Existe-t-il déjà une alerte d'un article dans ce statut ? */
    boolean existsByArticleIdAndStatut(Long articleId, StatutAlerte statut);

    void deleteByArticleId(Long articleId);

    /** Nombre d'alertes de l'entreprise dans un statut donné (KPI synthèse, statut NON_LUE).
     *  Filtre entreprise optionnel : :eid null -> pas de restriction. */
    @Query("select count(al) from Alerte al " +
            "where (:eid is null or al.entrepriseId = :eid) and al.statut = :statut")
    long countParStatut(@Param("eid") Long eid, @Param("statut") StatutAlerte statut);
}
