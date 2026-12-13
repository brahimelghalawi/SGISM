import '../core/network/api_service.dart';
import '../models/entreprise.dart';

/// Accès REST aux entreprises (/api/entreprises).
class EntrepriseService {
  final ApiService _api;
  EntrepriseService(this._api);

  Future<List<Entreprise>> getAll() async {
    final data = await _api.getList('/entreprises');
    return data
        .map((e) => Entreprise.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Entreprise> create(Entreprise entreprise) async {
    final data = await _api.post('/entreprises', entreprise.toJson());
    return Entreprise.fromJson(data);
  }

  Future<Entreprise> update(int id, Entreprise entreprise) async {
    final data = await _api.put('/entreprises/$id', entreprise.toJson());
    return Entreprise.fromJson(data);
  }

  /// Active ou désactive une entreprise via les endpoints dédiés.
  Future<Entreprise> setActive(int id, bool active) async {
    final data = await _api
        .patch('/entreprises/$id/${active ? 'activer' : 'desactiver'}');
    return Entreprise.fromJson(data);
  }

  /// Suppression DÉFINITIVE d'une entreprise et de toutes ses données associées
  /// (réservé au SUPER_ADMIN côté backend).
  Future<void> delete(int id) => _api.delete('/entreprises/$id');
}
