import '../core/network/api_service.dart';
import '../models/categorie.dart';

/// Accès REST aux catégories (/api/categories).
class CategorieService {
  final ApiService _api;
  CategorieService(this._api);

  Future<List<Categorie>> getAll() async {
    final data = await _api.getList('/categories');
    return data
        .map((e) => Categorie.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Categorie> create(Categorie categorie) async {
    final data = await _api.post('/categories', categorie.toJson());
    return Categorie.fromJson(data);
  }

  Future<Categorie> update(int id, Categorie categorie) async {
    final data = await _api.put('/categories/$id', categorie.toJson());
    return Categorie.fromJson(data);
  }

  Future<void> delete(int id) => _api.delete('/categories/$id');
}
