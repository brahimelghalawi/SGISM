package mr.sgisme.stock_service.exception;

/**
 * Conflit métier empêchant une opération (ex : suppression d'un utilisateur qui
 * possède un historique de mouvements, ou dernier ADMIN d'une entreprise).
 * Mappée en HTTP 409 par {@link GlobalExceptionHandler}.
 * <p>
 * Le {@link #code} est un identifiant STABLE et indépendant de la langue
 * (ex : {@code USER_HAS_HISTORY}) : le frontend l'utilise pour afficher un
 * message localisé (fr/ar/en) plutôt que le texte serveur.
 */
public class ConflictException extends RuntimeException {

    private final String code;

    public ConflictException(String code, String message) {
        super(message);
        this.code = code;
    }

    public String getCode() {
        return code;
    }
}
