import '../core/network/api_service.dart';
import '../models/utilisateur.dart';

/// Accès REST aux utilisateurs (/api/utilisateurs).
class UtilisateurService {
  final ApiService _api;
  UtilisateurService(this._api);

  Future<List<Utilisateur>> getAll() async {
    final data = await _api.getList('/utilisateurs');
    return data
        .map((e) => Utilisateur.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Crée un utilisateur. [motDePasse] est requis côté backend pour pouvoir se connecter.
  Future<Utilisateur> create(Utilisateur user, String motDePasse) async {
    final body = user.toJson()..['motDePasse'] = motDePasse;
    final data = await _api.post('/utilisateurs', body);
    return Utilisateur.fromJson(data);
  }

  Future<Utilisateur> update(int id, Utilisateur user,
      {String? motDePasse}) async {
    final body = user.toJson();
    if (motDePasse != null && motDePasse.isNotEmpty) {
      body['motDePasse'] = motDePasse;
    }
    final data = await _api.put('/utilisateurs/$id', body);
    return Utilisateur.fromJson(data);
  }

  Future<void> delete(int id) => _api.delete('/utilisateurs/$id');
}
