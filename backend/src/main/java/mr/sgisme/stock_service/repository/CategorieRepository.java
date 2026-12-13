package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.Categorie;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CategorieRepository extends JpaRepository<Categorie, Long> {
    List<Categorie> findByEntrepriseId(Long entrepriseId);

    /** Suppression en masse des catégories d'une entreprise (cascade). */
    @Modifying
    @Query("delete from Categorie c where c.entrepriseId = :entrepriseId")
    void deleteByEntrepriseId(@Param("entrepriseId") Long entrepriseId);
}
