package mr.sgisme.stock_service.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    private static final String SECURITY_SCHEME = "bearerAuth";

    @Bean
    public OpenAPI stockOpenAPI() {
        return new OpenAPI()
                .info(new Info()
                        .title("SGISME - Stock Service API")
                        .description("API REST du système de gestion de stock multi-entreprise (multi-tenant). "
                                + "Gestion des articles, catégories, entrepôts, stocks, mouvements, inventaires, "
                                + "alertes et prévisions. Authentification JWT via /api/auth/login : collez le "
                                + "token avec le bouton « Authorize » pour filtrer les données par entreprise.")
                        .version("1.0.0")
                        .contact(new Contact().name("SGISME").email("contact@sgisme.mr")))
                // Schéma de sécurité "bearerAuth" -> bouton Authorize dans Swagger UI.
                .components(new Components().addSecuritySchemes(SECURITY_SCHEME,
                        new SecurityScheme()
                                .type(SecurityScheme.Type.HTTP)
                                .scheme("bearer")
                                .bearerFormat("JWT")
                                .description("Collez ici le token JWT renvoyé par /api/auth/login.")))
                .addSecurityItem(new SecurityRequirement().addList(SECURITY_SCHEME));
    }
}
