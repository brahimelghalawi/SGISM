package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.Entrepot;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface EntrepotRepository extends JpaRepository<Entrepot, Long> {
    List<Entrepot> findByEntrepriseId(Long entrepriseId);

    /** Suppression en masse des entrepôts d'une entreprise (cascade). */
    @Modifying
    @Query("delete from Entrepot e where e.entrepriseId = :entrepriseId")
    void deleteByEntrepriseId(@Param("entrepriseId") Long entrepriseId);

    /** Nombre d'entrepôts de l'entreprise (KPI synthèse).
     *  Filtre entreprise optionnel : :eid null -> pas de restriction. */
    @Query("select count(e) from Entrepot e where (:eid is null or e.entrepriseId = :eid)")
    long countParEntreprise(@Param("eid") Long eid);
}
