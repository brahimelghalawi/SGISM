package mr.sgisme.stock_service.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import mr.sgisme.stock_service.entity.Utilisateur;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

/**
 * Génération et lecture des JWT (HS256).
 * <p>
 * Le token transporte fonctionnellement : userId (subject), role, entrepriseId, email.
 * Aucune dépendance à Spring Security : le JWT est utilisé pour le filtrage métier,
 * pas pour rejeter les requêtes (cf. mode permitAll).
 */
@Service
public class JwtService {

    private final SecretKey key;
    private final long expirationMs;

    public JwtService(@Value("${app.jwt.secret}") String secret,
                      @Value("${app.jwt.expiration}") long expirationMs) {
        this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.expirationMs = expirationMs;
    }

    /** Génère un JWT signé pour l'utilisateur donné (expiration = app.jwt.expiration). */
    public String generateToken(Utilisateur user) {
        Date now = new Date();
        Date expiry = new Date(now.getTime() + expirationMs);
        return Jwts.builder()
                .subject(String.valueOf(user.getId()))
                .claim("role", user.getRole() != null ? user.getRole().name() : null)
                .claim("entrepriseId", user.getEntrepriseId())
                .claim("email", user.getEmail())
                .issuedAt(now)
                .expiration(expiry)
                .signWith(key)
                .compact();
    }

    /** Analyse et vérifie la signature + l'expiration. Lève une exception si invalide. */
    public Claims parseClaims(String token) {
        return Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public long getExpirationMs() {
        return expirationMs;
    }
}
