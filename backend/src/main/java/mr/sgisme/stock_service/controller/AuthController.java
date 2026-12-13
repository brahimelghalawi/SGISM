package mr.sgisme.stock_service.controller;

import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.AuthResponse;
import mr.sgisme.stock_service.dto.LoginRequest;
import mr.sgisme.stock_service.dto.ProfileUpdateRequest;
import mr.sgisme.stock_service.service.AuthService;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@Tag(name = "Authentification", description = "Connexion JWT et profil courant")
public class AuthController {

    private final AuthService authService;

    /** Connexion : renvoie un JWT + les infos utilisateur. Seule route pouvant renvoyer 401. */
    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest request) {
        return authService.login(request);
    }

    /** Infos de l'utilisateur courant, déduites du token (header Authorization: Bearer ...). */
    @GetMapping("/me")
    public AuthResponse me() {
        return authService.me();
    }

    /** Mise à jour du profil de l'utilisateur courant (token). Rôle/entreprise non modifiables. */
    @PutMapping("/me")
    public AuthResponse updateProfile(@Valid @RequestBody ProfileUpdateRequest request) {
        return authService.updateProfile(request);
    }
}
