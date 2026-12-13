package mr.sgisme.stock_service.security;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.web.access.AccessDeniedHandler;
import org.springframework.stereotype.Component;

import java.io.IOException;

/**
 * Renvoyé quand un utilisateur AUTHENTIFIÉ tente d'accéder à une ressource pour
 * laquelle son rôle n'est pas autorisé -> HTTP 403 JSON propre.
 */
@Component
@RequiredArgsConstructor
public class RestAccessDeniedHandler implements AccessDeniedHandler {

    private final ObjectMapper objectMapper;

    @Override
    public void handle(HttpServletRequest request, HttpServletResponse response,
                       AccessDeniedException accessDeniedException) throws IOException {
        SecurityResponses.write(objectMapper, response, HttpStatus.FORBIDDEN,
                "Accès refusé : votre rôle ne permet pas cette opération.");
    }
}
