package mr.sgisme.stock_service.exception;

/**
 * Erreur d'authentification (identifiants invalides, absence de contexte sur /me).
 * Mappée en HTTP 401 par {@link GlobalExceptionHandler}.
 * C'est la seule famille d'erreurs autorisée à renvoyer 401 dans ce service permissif.
 */
public class UnauthorizedException extends RuntimeException {
    public UnauthorizedException(String message) {
        super(message);
    }
}
