package mr.sgisme.stock_service.security;

import io.jsonwebtoken.Claims;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import mr.sgisme.stock_service.enums.Role;
import org.springframework.lang.NonNull;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

/**
 * Filtre exécuté à chaque requête. Lit le token "Authorization: Bearer ..." :
 * <ul>
 *   <li>token valide -> alimente le {@link CurrentUserContext} (filtrage métier, phase 1)
 *       ET pose une {@code Authentication} dans le {@code SecurityContextHolder} avec
 *       l'autorité {@code ROLE_<role>} (autorisation Spring Security, phase 2) ;</li>
 *   <li>token absent, invalide ou expiré -> on ne pose AUCUNE authentication ; la requête
 *       continue en anonyme et sera rejetée (401) par la chaîne de sécurité si la route
 *       est protégée.</li>
 * </ul>
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class JwtAuthFilter extends OncePerRequestFilter {

    private static final String AUTH_HEADER = "Authorization";
    private static final String BEARER_PREFIX = "Bearer ";

    private final JwtService jwtService;
    private final CurrentUserContext currentUserContext;

    @Override
    protected void doFilterInternal(@NonNull HttpServletRequest request,
                                    @NonNull HttpServletResponse response,
                                    @NonNull FilterChain filterChain)
            throws ServletException, IOException {
        try {
            String header = request.getHeader(AUTH_HEADER);
            if (header != null && header.startsWith(BEARER_PREFIX)) {
                String token = header.substring(BEARER_PREFIX.length()).trim();
                try {
                    Claims claims = jwtService.parseClaims(token);
                    Long userId = parseLong(claims.getSubject());
                    Role role = parseRole(claims.get("role", String.class));
                    Long entrepriseId = parseLong(String.valueOf(claims.get("entrepriseId")));

                    currentUserContext.set(new CurrentUserContext.UserCtx(
                            userId, role, entrepriseId, true));

                    // Autorisation Spring Security : autorité ROLE_<role> pour @PreAuthorize
                    // et pour la règle authenticated(). Sans rôle exploitable, la liste reste
                    // vide -> authentifié mais aucune permission de rôle (403 sur @PreAuthorize).
                    List<GrantedAuthority> authorities = (role != null)
                            ? List.of(new SimpleGrantedAuthority("ROLE_" + role.name()))
                            : List.of();
                    UsernamePasswordAuthenticationToken authentication =
                            new UsernamePasswordAuthenticationToken(userId, null, authorities);
                    SecurityContextHolder.getContext().setAuthentication(authentication);
                } catch (Exception ex) {
                    // Token invalide / expiré -> on ignore et on continue en mode permissif.
                    log.debug("[JWT] Token ignoré (invalide ou expiré) : {}", ex.getMessage());
                }
            }
            filterChain.doFilter(request, response);
        } finally {
            currentUserContext.clear();
        }
    }

    private Long parseLong(String value) {
        if (value == null || value.isBlank() || "null".equalsIgnoreCase(value)) {
            return null;
        }
        try {
            return Long.parseLong(value.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private Role parseRole(String value) {
        if (value == null) {
            return null;
        }
        try {
            return Role.valueOf(value);
        } catch (IllegalArgumentException e) {
            return null;
        }
    }
}
