package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.Entreprise;
import mr.sgisme.stock_service.enums.StatutEntreprise;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface EntrepriseRepository extends JpaRepository<Entreprise, Long> {
    Optional<Entreprise> findByNom(String nom);

    long countByStatut(StatutEntreprise statut);
}
