import '../core/network/api_service.dart';
import '../models/alerte.dart';

/// Accès REST aux alertes (/api/alertes).
class AlerteService {
  final ApiService _api;
  AlerteService(this._api);

  Future<List<Alerte>> getAll() async {
    final data = await _api.getList('/alertes');
    final list =
        data.map((e) => Alerte.fromJson(e as Map<String, dynamic>)).toList();
    list.sort((a, b) => (b.dateCreation ?? DateTime(2000))
        .compareTo(a.dateCreation ?? DateTime(2000)));
    return list;
  }

  /// Marque une alerte NON_LUE comme LUE via PUT /api/alertes/{id}/lire.
  /// Renvoie l'alerte mise à jour telle que retournée par le backend.
  Future<Alerte> marquerCommeLue(int id) async {
    final data = await _api.put('/alertes/$id/lire', const {});
    return Alerte.fromJson(data);
  }

  Future<void> delete(int id) => _api.delete('/alertes/$id');
}
