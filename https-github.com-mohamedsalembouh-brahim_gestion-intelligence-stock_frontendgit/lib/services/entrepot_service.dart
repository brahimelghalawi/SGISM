import '../core/network/api_service.dart';
import '../models/entrepot.dart';

/// Accès REST aux entrepôts (/api/entrepots).
class EntrepotService {
  final ApiService _api;
  EntrepotService(this._api);

  Future<List<Entrepot>> getAll() async {
    final data = await _api.getList('/entrepots');
    return data
        .map((e) => Entrepot.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Entrepot> create(Entrepot entrepot) async {
    final data = await _api.post('/entrepots', entrepot.toJson());
    return Entrepot.fromJson(data);
  }

  Future<Entrepot> update(int id, Entrepot entrepot) async {
    final data = await _api.put('/entrepots/$id', entrepot.toJson());
    return Entrepot.fromJson(data);
  }

  Future<void> delete(int id) => _api.delete('/entrepots/$id');
}
