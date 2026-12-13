import '../core/network/api_service.dart';
import '../models/auth_user.dart';

/// Accès REST à l'authentification (/api/auth).
class AuthService {
  final ApiService _api;
  AuthService(this._api);

  /// Connexion : renvoie le token + les infos utilisateur.
  /// Le backend renvoie { token, userId, nom, prenom, email, role, entrepriseId, entrepriseNom }.
  Future<({String token, AuthUser user})> login(
      String email, String motDePasse) async {
    final data = await _api.post('/auth/login', {
      'email': email,
      'motDePasse': motDePasse,
    });
    final token = data['token'] as String? ?? '';
    return (token: token, user: AuthUser.fromJson(data));
  }

  /// Renvoie l'utilisateur courant à partir du token (header Authorization).
  Future<AuthUser> me() async {
    final data = await _api.getObject('/auth/me');
    return AuthUser.fromJson(data);
  }

  /// Met à jour le profil de l'utilisateur courant (token). [motDePasse] vide/null
  /// = inchangé. Le rôle et l'entreprise ne sont pas modifiables via cet appel.
  Future<AuthUser> updateProfile({
    required String nom,
    String? prenom,
    String? email,
    String? motDePasse,
  }) async {
    final body = <String, dynamic>{
      'nom': nom,
      'prenom': prenom,
      'email': email,
    };
    if (motDePasse != null && motDePasse.isNotEmpty) {
      body['motDePasse'] = motDePasse;
    }
    final data = await _api.put('/auth/me', body);
    return AuthUser.fromJson(data);
  }
}
