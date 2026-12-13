import '../core/network/api_service.dart';
import '../models/mouvement_stock.dart';

/// Accès REST aux mouvements de stock (/api/mouvements).
class MouvementService {
  final ApiService _api;
  MouvementService(this._api);

  Future<List<MouvementStock>> getAll() async {
    final data = await _api.getList('/mouvements');
    final list = data
        .map((e) => MouvementStock.fromJson(e as Map<String, dynamic>))
        .toList();
    // Plus récent en premier.
    list.sort((a, b) => (b.dateMouvement ?? DateTime(2000))
        .compareTo(a.dateMouvement ?? DateTime(2000)));
    return list;
  }

  Future<MouvementStock> create(MouvementStock mouvement) async {
    final data = await _api.post('/mouvements', mouvement.toJson());
    return MouvementStock.fromJson(data);
  }

  Future<MouvementStock> update(int id, MouvementStock mouvement) async {
    final data = await _api.put('/mouvements/$id', mouvement.toJson());
    return MouvementStock.fromJson(data);
  }

  Future<void> delete(int id) => _api.delete('/mouvements/$id');
}
