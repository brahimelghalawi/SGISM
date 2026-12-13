import '../core/network/api_service.dart';
import '../models/article.dart';

/// Accès REST aux articles (/api/articles).
class ArticleService {
  final ApiService _api;
  ArticleService(this._api);

  Future<List<Article>> getAll() async {
    final data = await _api.getList('/articles');
    return data
        .map((e) => Article.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Article> getById(int id) async {
    final data = await _api.getObject('/articles/$id');
    return Article.fromJson(data);
  }

  Future<Article> create(Article article) async {
    final data = await _api.post('/articles', article.toJson());
    return Article.fromJson(data);
  }

  Future<Article> update(int id, Article article) async {
    final data = await _api.put('/articles/$id', article.toJson());
    return Article.fromJson(data);
  }

  Future<void> delete(int id) => _api.delete('/articles/$id');
}
