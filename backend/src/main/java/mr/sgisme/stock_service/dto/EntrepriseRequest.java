package mr.sgisme.stock_service.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.Data;
import mr.sgisme.stock_service.enums.StatutEntreprise;

import java.time.LocalDate;

@Data
public class EntrepriseRequest {
    @NotBlank
    private String nom;
    private String adresse;
    /**
     * Téléphone : EXACTEMENT 8 chiffres ET commençant par 2, 3 ou 4 (numéros valides
     * en Mauritanie). {@code null} est toléré (champ optionnel côté serveur), mais toute
     * valeur fournie doit respecter ce format, sinon réponse 400. Le message reste
     * générique ; l'UI affiche un libellé localisé.
     */
    @Pattern(regexp = "^[234][0-9]{7}$",
            message = "Le numéro de téléphone doit contenir 8 chiffres et commencer par 2, 3 ou 4.")
    private String telephone;
    private String email;
    private LocalDate dateCreation;
    private StatutEntreprise statut;
}
