package mr.sgisme.stock_service.security;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;

import java.io.IOException;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Écrit un corps d'erreur JSON homogène avec {@code GlobalExceptionHandler}
 * (timestamp / status / error / message) pour les rejets de sécurité 401 et 403
 * survenant AU NIVEAU du filtre (avant d'atteindre les contrôleurs).
 */
final class SecurityResponses {

    private SecurityResponses() {
    }

    static void write(ObjectMapper objectMapper, HttpServletResponse response,
                      HttpStatus status, String message) throws IOException {
        response.setStatus(status.value());
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setCharacterEncoding("UTF-8");

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("timestamp", LocalDateTime.now().toString());
        body.put("status", status.value());
        body.put("error", status.getReasonPhrase());
        body.put("message", message);

        objectMapper.writeValue(response.getWriter(), body);
    }
}
