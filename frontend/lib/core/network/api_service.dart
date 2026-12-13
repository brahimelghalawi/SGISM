import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_config.dart';
import 'api_exception.dart';

/// Client REST générique et réutilisable.
///
/// Centralise les appels GET / POST / PUT / DELETE vers le backend
/// et gère le décodage JSON ainsi que les erreurs réseau / HTTP.
class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Token JWT courant ajouté automatiquement à chaque requête (si présent).
  /// Alimenté par l'AuthProvider à la connexion, effacé à la déconnexion.
  String? authToken;

  /// Callback invoqué si le serveur renvoie 401 (token expiré/invalide) ->
  /// l'AuthProvider l'utilise pour déconnecter et renvoyer vers Login.
  void Function()? onUnauthorized;

  Uri _uri(String path) =>
      Uri.parse("${ApiConfig.baseUrl}${ApiConfig.apiPrefix}$path");

  /// En-têtes construits à chaque requête : type JSON + token JWT.
  Map<String, String> get _headers {
    final headers = <String, String>{
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
    final token = authToken;
    if (token != null && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }
    return headers;
  }

  /// GET d'une liste -> renvoie une liste de Map décodée.
  Future<List<dynamic>> getList(String path) async {
    final body = await _send(() => _client.get(_uri(path), headers: _headers));
    if (body == null || body.isEmpty) return [];
    final decoded = jsonDecode(body);
    if (decoded is List) return decoded;
    return [];
  }

  /// GET d'un objet unique -> renvoie une Map décodée.
  Future<Map<String, dynamic>> getObject(String path) async {
    final body = await _send(() => _client.get(_uri(path), headers: _headers));
    return jsonDecode(body ?? "{}") as Map<String, dynamic>;
  }

  /// POST d'un objet -> renvoie la ressource créée.
  Future<Map<String, dynamic>> post(
      String path, Map<String, dynamic> data) async {
    final body = await _send(
      () => _client.post(_uri(path),
          headers: _headers, body: jsonEncode(data)),
    );
    if (body == null || body.isEmpty) return {};
    return jsonDecode(body) as Map<String, dynamic>;
  }

  /// PUT d'un objet -> renvoie la ressource mise à jour.
  Future<Map<String, dynamic>> put(
      String path, Map<String, dynamic> data) async {
    final body = await _send(
      () => _client.put(_uri(path), headers: _headers, body: jsonEncode(data)),
    );
    if (body == null || body.isEmpty) return {};
    return jsonDecode(body) as Map<String, dynamic>;
  }

  /// PATCH d'une ressource (mise à jour partielle) -> renvoie la ressource mise à jour.
  /// [data] est optionnel : certains endpoints PATCH n'attendent pas de corps.
  Future<Map<String, dynamic>> patch(String path,
      [Map<String, dynamic>? data]) async {
    final body = await _send(
      () => _client.patch(_uri(path),
          headers: _headers, body: data == null ? null : jsonEncode(data)),
    );
    if (body == null || body.isEmpty) return {};
    return jsonDecode(body) as Map<String, dynamic>;
  }

  /// DELETE d'une ressource.
  Future<void> delete(String path) async {
    await _send(() => _client.delete(_uri(path), headers: _headers));
  }

  /// Exécute la requête, applique le timeout et vérifie le statut HTTP.
  Future<String?> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(ApiConfig.timeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return utf8.decode(response.bodyBytes);
      }
      // 401 : token invalide/expiré -> on prévient l'app pour déconnecter.
      if (response.statusCode == 401) {
        onUnauthorized?.call();
      }
      throw ApiException(
        "Erreur HTTP ${response.statusCode}",
        statusCode: response.statusCode,
        serverMessage: _extractServerField(response.bodyBytes, 'message'),
        serverCode: _extractServerField(response.bodyBytes, 'code'),
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      // Le serveur n'a pas répondu dans le délai imparti.
      throw ApiException(
        "Délai d'attente dépassé : le serveur n'a pas répondu à temps.",
        isNetworkError: true,
      );
    } catch (e) {
      // SocketException, ClientException, HandshakeException… : la requête
      // n'a jamais atteint le serveur. Pas de dart:io ici (compat. web).
      throw ApiException(
        "Connexion au serveur impossible.",
        isNetworkError: true,
      );
    }
  }

  /// Extrait un champ texte du corps d'erreur JSON du backend
  /// (`{ "status": 400, "message": "…", "code": "…" }`). Renvoie `null` si le
  /// corps est vide, illisible, ou si le champ est absent/non exploitable.
  String? _extractServerField(List<int> bodyBytes, String field) {
    try {
      if (bodyBytes.isEmpty) return null;
      final decoded = jsonDecode(utf8.decode(bodyBytes));
      if (decoded is Map) {
        final value = decoded[field];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }
    } catch (_) {
      // Corps non-JSON ou inattendu : on ignore, le message générique prendra le relais.
    }
    return null;
  }
}
