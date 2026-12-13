package mr.sgisme.stock_service.repository;

import mr.sgisme.stock_service.entity.Utilisateur;
import mr.sgisme.stock_service.enums.Role;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UtilisateurRepository extends JpaRepository<Utilisateur, Long> {
    Optional<Utilisateur> findByEmail(String email);

    List<Utilisateur> findByEntrepriseId(Long entrepriseId);

    /** Utilisateurs ayant un rôle donné (ex : SUPER_ADMIN ne voit que les ADMIN). */
    List<Utilisateur> findByRole(Role role);

    /** Nombre de comptes d'un rôle donné dans une entreprise (garde-fou « dernier ADMIN »). */
    long countByEntrepriseIdAndRole(Long entrepriseId, Role role);

    /** Suppression en masse des utilisateurs d'une entreprise (cascade). */
    @Modifying
    @Query("delete from Utilisateur u where u.entrepriseId = :entrepriseId")
    void deleteByEntrepriseId(@Param("entrepriseId") Long entrepriseId);
}
