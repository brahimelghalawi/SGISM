package mr.sgisme.stock_service.config;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.security.JwtAuthFilter;
import mr.sgisme.stock_service.security.RestAccessDeniedHandler;
import mr.sgisme.stock_service.security.RestAuthenticationEntryPoint;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.util.List;

/**
 * Sécurité de la phase 2 : authentification JWT EXIGÉE sur tous les endpoints métier,
 * sauf les routes publiques ci-dessous. L'autorisation par rôle est portée par les
 * annotations {@code @PreAuthorize} sur les contrôleurs (méthodes de sécurité activées
 * via {@link EnableMethodSecurity}).
 * <ul>
 *   <li>Pas de token / token invalide sur route protégée -> 401 (entry point).</li>
 *   <li>Token valide mais rôle non autorisé -> 403 (access denied handler / @PreAuthorize).</li>
 * </ul>
 * STATELESS + CSRF off (API JWT) ; CORS inchangé (app mobile).
 */
@Configuration
@EnableMethodSecurity
@RequiredArgsConstructor
public class SecurityConfig {

    private final JwtAuthFilter jwtAuthFilter;
    private final RestAuthenticationEntryPoint authenticationEntryPoint;
    private final RestAccessDeniedHandler accessDeniedHandler;

    /**
     * Routes publiques (accessibles SANS token) :
     * <ul>
     *   <li>connexion ;</li>
     *   <li>Swagger / OpenAPI (dev — à fermer au déploiement) ;</li>
     *   <li>page d'erreur technique (pour ne pas transformer un 404/500 en 401).</li>
     * </ul>
     * Le préflight CORS (OPTIONS) est autorisé séparément.
     */
    private static final String[] PUBLIC_MATCHERS = {
            "/swagger-ui.html",
            "/swagger-ui/**",
            "/v3/api-docs",
            "/v3/api-docs/**",
            "/v3/api-docs.yaml",
            "/swagger-resources/**",
            "/webjars/**",
            "/error"
    };

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .csrf(AbstractHttpConfigurer::disable)
                .cors(Customizer.withDefaults())
                .sessionManagement(sm -> sm.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        // Préflight CORS : jamais authentifié (sinon l'app mobile casse).
                        .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                        // Connexion : seule route d'auth publique (me / updateProfile exigent un token).
                        .requestMatchers(HttpMethod.POST, "/api/auth/login").permitAll()
                        .requestMatchers(PUBLIC_MATCHERS).permitAll()
                        // Tout le reste exige un JWT valide ; le rôle est vérifié par @PreAuthorize.
                        .anyRequest().authenticated())
                .exceptionHandling(ex -> ex
                        .authenticationEntryPoint(authenticationEntryPoint)
                        .accessDeniedHandler(accessDeniedHandler))
                .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration config = new CorsConfiguration();
        config.setAllowedOriginPatterns(List.of("*"));
        config.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "PATCH", "OPTIONS"));
        config.setAllowedHeaders(List.of("*"));
        config.setAllowCredentials(false);
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return source;
    }
}
