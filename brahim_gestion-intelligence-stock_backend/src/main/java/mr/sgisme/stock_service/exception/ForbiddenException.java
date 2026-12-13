package mr.sgisme.stock_service.exception;

/**
 * Accès interdit pour une raison métier (ex : entreprise désactivée).
 * Mappée en HTTP 403 par {@link GlobalExceptionHandler}.
 */
public class ForbiddenException extends RuntimeException {
    public ForbiddenException(String message) {
        super(message);
    }
}
