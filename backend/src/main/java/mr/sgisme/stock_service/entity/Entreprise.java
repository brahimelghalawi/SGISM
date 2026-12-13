package mr.sgisme.stock_service.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import mr.sgisme.stock_service.enums.StatutEntreprise;

import java.time.LocalDate;

@Entity
@Table(name = "entreprise")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Entreprise {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String nom;

    private String adresse;

    private String telephone;

    private String email;

    private LocalDate dateCreation;

    @Enumerated(EnumType.STRING)
    private StatutEntreprise statut;
}
