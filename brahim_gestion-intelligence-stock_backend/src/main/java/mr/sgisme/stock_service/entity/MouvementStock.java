package mr.sgisme.stock_service.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import mr.sgisme.stock_service.enums.TypeMouvement;

import java.time.LocalDateTime;

@Entity
@Table(name = "mouvement_stock")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class MouvementStock {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    /**
     * Numéro de référence lisible et unique par entreprise, au format
     * {@code MVT-{année}-{séquence}} (ex. {@code MVT-2026-0001}). Généré
     * automatiquement à la création du mouvement. Nullable pour les anciens
     * enregistrements créés avant l'ajout du champ (pas de génération rétroactive).
     */
    @Column(name = "reference", length = 32)
    private String reference;

    @Enumerated(EnumType.STRING)
    private TypeMouvement type;

    private int quantite;

    private LocalDateTime dateMouvement;

    private String motif;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "article_id")
    private Article article;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "entrepot_id")
    private Entrepot entrepot;

    /**
     * Entrepôt de destination, utilisé uniquement pour les mouvements de type
     * {@link TypeMouvement#TRANSFERT}. Nullable pour tous les autres types.
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "entrepot_destination_id")
    private Entrepot entrepotDestination;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "utilisateur_id")
    private Utilisateur utilisateur;

    @Column(name = "entreprise_id")
    private Long entrepriseId;
}
