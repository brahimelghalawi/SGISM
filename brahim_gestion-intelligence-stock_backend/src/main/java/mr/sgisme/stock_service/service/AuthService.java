package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.AuthResponse;
import mr.sgisme.stock_service.dto.LoginRequest;
import mr.sgisme.stock_service.dto.ProfileUpdateRequest;

public interface AuthService {

    /** Vérifie les identifiants et renvoie un JWT + les infos utilisateur. */
    AuthResponse login(LoginRequest request);

    /** Renvoie les infos de l'utilisateur courant à partir du contexte (token). */
    AuthResponse me();

    /**
     * Met à jour le profil de l'utilisateur COURANT (token) : nom, prénom, email
     * et, si fourni, mot de passe (re-hashé). Le rôle et l'entreprise sont préservés.
     */
    AuthResponse updateProfile(ProfileUpdateRequest request);
}
