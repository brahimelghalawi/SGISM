package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.Inventaire;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface InventaireRepository extends JpaRepository<Inventaire, Long> {
    List<Inventaire> findByEntrepriseId(Long entrepriseId);

    /** Un utilisateur a-t-il réalisé des inventaires ? (garde-fou suppression user). */
    boolean existsByUtilisateurId(Long utilisateurId);

    /** Suppression en masse des inventaires d'une entreprise (cascade). */
    @Modifying
    @Query("delete from Inventaire i where i.entrepriseId = :entrepriseId")
    void deleteByEntrepriseId(@Param("entrepriseId") Long entrepriseId);
}
