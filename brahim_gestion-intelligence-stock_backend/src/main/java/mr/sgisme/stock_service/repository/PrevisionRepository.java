package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.Prevision;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PrevisionRepository extends JpaRepository<Prevision, Long> {
    List<Prevision> findByEntrepriseId(Long entrepriseId);

    List<Prevision> findByArticleId(Long articleId);

    /** Suppression en masse des prévisions d'une entreprise (cascade). */
    @Modifying
    @Query("delete from Prevision p where p.entrepriseId = :entrepriseId")
    void deleteByEntrepriseId(@Param("entrepriseId") Long entrepriseId);
}
