package mr.sgisme.stock_service.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "ligne_inventaire")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class LigneInventaire {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "inventaire_id")
    private Inventaire inventaire;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "article_id")
    private Article article;

    /** Stock théorique au démarrage de l'inventaire (ce que la base pensait avoir). */
    private int quantiteTheorique;

    /** Quantité réellement comptée. {@code null} tant que la ligne n'a pas été saisie. */
    private Integer quantitePhysique;

    /** Écart = quantitePhysique - quantiteTheorique. {@code null} tant que non comptée. */
    private Integer ecart;

    /** Isolation multi-entreprise (cohérent avec les autres entités). */
    @Column(name = "entreprise_id")
    private Long entrepriseId;
}
