import '../core/network/api_service.dart';
import '../models/stock.dart';

/// Accès REST aux stocks par entrepôt (/api/stocks).
class StockService {
  final ApiService _api;
  StockService(this._api);

  Future<List<Stock>> getAll() async {
    final data = await _api.getList('/stocks');
    return data.map((e) => Stock.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Stocks d'un article donné (filtré côté client).
  Future<List<Stock>> getByArticle(int articleId) async {
    final all = await getAll();
    return all.where((s) => s.articleId == articleId).toList();
  }

  Future<Stock> create(Stock stock) async {
    final data = await _api.post('/stocks', stock.toJson());
    return Stock.fromJson(data);
  }

  Future<Stock> update(int id, Stock stock) async {
    final data = await _api.put('/stocks/$id', stock.toJson());
    return Stock.fromJson(data);
  }

  Future<void> delete(int id) => _api.delete('/stocks/$id');
}
