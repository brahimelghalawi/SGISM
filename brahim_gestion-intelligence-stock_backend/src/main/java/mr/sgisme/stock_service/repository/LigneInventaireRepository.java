package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.LigneInventaire;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface LigneInventaireRepository extends JpaRepository<LigneInventaire, Long> {
    List<LigneInventaire> findByInventaireId(Long inventaireId);

    Optional<LigneInventaire> findByInventaireIdAndArticleId(Long inventaireId, Long articleId);

    List<LigneInventaire> findByEntrepriseId(Long entrepriseId);

    /** Suppression en masse des lignes d'inventaire d'une entreprise (cascade). */
    @Modifying
    @Query("delete from LigneInventaire l where l.entrepriseId = :entrepriseId")
    void deleteByEntrepriseId(@Param("entrepriseId") Long entrepriseId);
}
