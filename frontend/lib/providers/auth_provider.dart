import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/auth/permissions.dart';
import '../core/network/api_exception.dart';
import '../core/network/api_service.dart';
import '../models/auth_user.dart';
import '../models/utilisateur.dart' show Role;
import '../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Cause d'un échec de connexion, traduite côté UI (cf. LoginScreen).
enum AuthError { invalidCredentials, entrepriseDisabled, serverUnreachable, generic }

/// Gère l'état d'authentification : connexion, déconnexion, auto-login
/// et stockage sécurisé du token.
class AuthProvider extends ChangeNotifier {
  static const _kToken = 'jwt_token';
  static const _kUser = 'auth_user';

  final ApiService _api;
  final AuthService _authService;
  final FlutterSecureStorage _storage;

  AuthProvider(this._api, this._authService, {FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage() {
    // Si une requête renvoie 401 (token expiré), on déconnecte automatiquement.
    _api.onUnauthorized = _handleUnauthorized;
  }

  AuthStatus _status = AuthStatus.unknown;
  AuthStatus get status => _status;

  AuthUser? _user;
  AuthUser? get user => _user;

  String? _token;
  String? get token => _token;

  bool _loading = false;
  bool get loading => _loading;

  AuthError? _error;
  AuthError? get error => _error;

  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Permissions get permissions => Permissions(_user?.role ?? Role.magasinier);

  /// Au démarrage : tente de restaurer la session depuis le stockage sécurisé.
  Future<void> tryAutoLogin() async {
    try {
      final token = await _storage.read(key: _kToken);
      final userJson = await _storage.read(key: _kUser);
      if (token == null || token.isEmpty || userJson == null) {
        _setUnauthenticated();
        return;
      }
      _token = token;
      _api.authToken = token;
      _user = AuthUser.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
      _status = AuthStatus.authenticated;
      notifyListeners();

      // Validation best-effort du token côté serveur (rafraîchit aussi le profil).
      try {
        final fresh = await _authService.me();
        _user = fresh;
        await _storage.write(key: _kUser, value: jsonEncode(fresh.toJson()));
        notifyListeners();
      } catch (_) {
        // Serveur injoignable -> on garde la session locale (mode hors-ligne tolérant).
        // Token rejeté (401) -> _handleUnauthorized aura déjà déconnecté.
      }
    } catch (_) {
      _setUnauthenticated();
    }
  }

  /// Connexion avec email + mot de passe.
  Future<bool> login(String email, String motDePasse) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _authService.login(email.trim(), motDePasse);
      _token = result.token;
      _user = result.user;
      _api.authToken = result.token;
      await _storage.write(key: _kToken, value: result.token);
      await _storage.write(key: _kUser, value: jsonEncode(result.user.toJson()));
      _status = AuthStatus.authenticated;
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _loading = false;
      _error = _messageFor(e);
      notifyListeners();
      return false;
    }
  }

  /// Met à jour le profil de l'utilisateur COURANT puis rafraîchit l'état local
  /// (et le stockage) : le nom affiché dans le drawer se met à jour immédiatement.
  /// [motDePasse] vide/null = mot de passe inchangé.
  Future<void> updateProfile({
    required String nom,
    String? prenom,
    String? email,
    String? motDePasse,
  }) async {
    final updated = await _authService.updateProfile(
      nom: nom,
      prenom: prenom,
      email: email,
      motDePasse: motDePasse,
    );
    _user = updated;
    await _storage.write(key: _kUser, value: jsonEncode(updated.toJson()));
    notifyListeners();
  }

  /// Déconnexion : efface le token et l'utilisateur.
  Future<void> logout() async {
    await _storage.delete(key: _kToken);
    await _storage.delete(key: _kUser);
    _setUnauthenticated();
  }

  void _handleUnauthorized() {
    // Appelé depuis ApiService quand un 401 survient.
    logout();
  }

  void _setUnauthenticated() {
    _token = null;
    _user = null;
    _api.authToken = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  AuthError _messageFor(Object e) {
    if (e is ApiException) {
      // 403 au login = entreprise désactivée (le backend ne renvoie 403 que
      // dans ce cas ; les identifiants invalides renvoient 401).
      if (e.statusCode == 403) {
        return AuthError.entrepriseDisabled;
      }
      if (e.statusCode == 401) {
        return AuthError.invalidCredentials;
      }
      if (e.isNetworkError || e.statusCode == null) {
        return AuthError.serverUnreachable;
      }
      return AuthError.generic;
    }
    final s = e.toString();
    if (s.contains('401')) return AuthError.invalidCredentials;
    if (s.contains('Connexion au serveur impossible') ||
        s.contains('Délai') ||
        s.contains('network')) {
      return AuthError.serverUnreachable;
    }
    return AuthError.generic;
  }
}
