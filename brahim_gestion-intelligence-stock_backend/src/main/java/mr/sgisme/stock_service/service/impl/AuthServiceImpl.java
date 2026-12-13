package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.AuthResponse;
import mr.sgisme.stock_service.dto.LoginRequest;
import mr.sgisme.stock_service.dto.ProfileUpdateRequest;
import mr.sgisme.stock_service.entity.Entreprise;
import mr.sgisme.stock_service.entity.Utilisateur;
import mr.sgisme.stock_service.enums.Role;
import mr.sgisme.stock_service.enums.StatutEntreprise;
import mr.sgisme.stock_service.exception.ForbiddenException;
import mr.sgisme.stock_service.exception.UnauthorizedException;
import mr.sgisme.stock_service.repository.EntrepriseRepository;
import mr.sgisme.stock_service.repository.UtilisateurRepository;
import mr.sgisme.stock_service.security.CurrentUserContext;
import mr.sgisme.stock_service.security.JwtService;
import mr.sgisme.stock_service.service.AuthService;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AuthServiceImpl implements AuthService {

    private final UtilisateurRepository utilisateurRepository;
    private final EntrepriseRepository entrepriseRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final CurrentUserContext currentUserContext;

    @Override
    public AuthResponse login(LoginRequest request) {
        Utilisateur user = utilisateurRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new UnauthorizedException("Email ou mot de passe incorrect."));

        if (!user.isActif()) {
            throw new UnauthorizedException("Compte désactivé. Contactez votre administrateur.");
        }
        if (user.getMotDePasse() == null
                || !passwordEncoder.matches(request.getMotDePasse(), user.getMotDePasse())) {
            throw new UnauthorizedException("Email ou mot de passe incorrect.");
        }

        // Une entreprise désactivée (INACTIVE) rend TOUS ses comptes inaccessibles.
        // Exception : le SUPER_ADMIN (administrateur plateforme) n'appartient à
        // aucune entreprise métier et peut toujours se connecter.
        if (user.getRole() != Role.SUPER_ADMIN && user.getEntrepriseId() != null) {
            Entreprise entreprise = entrepriseRepository.findById(user.getEntrepriseId())
                    .orElse(null);
            if (entreprise != null && entreprise.getStatut() == StatutEntreprise.INACTIVE) {
                throw new ForbiddenException(
                        "Entreprise désactivée, contactez l'administrateur.");
            }
        }

        String token = jwtService.generateToken(user);
        return toResponse(user, token);
    }

    @Override
    public AuthResponse me() {
        Long userId = currentUserContext.getUserId();
        if (userId == null) {
            throw new UnauthorizedException("Aucun utilisateur authentifié.");
        }
        Utilisateur user = utilisateurRepository.findById(userId)
                .orElseThrow(() -> new UnauthorizedException("Utilisateur introuvable."));
        return toResponse(user, null);
    }

    @Override
    @Transactional
    public AuthResponse updateProfile(ProfileUpdateRequest request) {
        Long userId = currentUserContext.getUserId();
        if (userId == null) {
            throw new UnauthorizedException("Aucun utilisateur authentifié.");
        }
        Utilisateur user = utilisateurRepository.findById(userId)
                .orElseThrow(() -> new UnauthorizedException("Utilisateur introuvable."));

        // Mise à jour des champs personnels uniquement. Le rôle, l'entreprise et
        // l'état actif sont volontairement préservés (un utilisateur ne peut pas
        // s'auto-promouvoir ni changer d'entreprise via son profil).
        user.setNom(request.getNom());
        user.setPrenom(request.getPrenom());
        user.setEmail(request.getEmail());
        // Mot de passe : vide / null = inchangé ; sinon re-hashé en BCrypt.
        if (request.getMotDePasse() != null && !request.getMotDePasse().isBlank()) {
            user.setMotDePasse(passwordEncoder.encode(request.getMotDePasse()));
        }
        utilisateurRepository.save(user);
        return toResponse(user, null);
    }

    private AuthResponse toResponse(Utilisateur user, String token) {
        String entrepriseNom = null;
        if (user.getEntrepriseId() != null) {
            entrepriseNom = entrepriseRepository.findById(user.getEntrepriseId())
                    .map(Entreprise::getNom)
                    .orElse(null);
        }
        return AuthResponse.builder()
                .token(token)
                .userId(user.getId())
                .nom(user.getNom())
                .prenom(user.getPrenom())
                .email(user.getEmail())
                .role(user.getRole())
                .entrepriseId(user.getEntrepriseId())
                .entrepriseNom(entrepriseNom)
                .build();
    }
}
