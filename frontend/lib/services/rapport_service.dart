import '../core/network/api_service.dart';
import '../models/rapport.dart';

/// Accès REST aux rapports & agrégations (/api/rapports).
///
/// Tout est calculé côté backend (requêtes GROUP BY) et filtré par l'entreprise
/// du contexte ; on ne fait que désérialiser les séries prêtes à tracer.
class RapportService {
  final ApiService _api;
  RapportService(this._api);

  /// Fenêtre d'analyse par défaut (jours) pour les séries temporelles.
  static const int defaultJours = 30;

  /// Vue d'ensemble chiffrée (KPI).
  Future<RapportSynthese> getSynthese() async {
    final data = await _api.getObject('/rapports/synthese');
    return RapportSynthese.fromJson(data);
  }

  /// Série temporelle des entrées/sorties par jour sur la fenêtre [jours].
  Future<List<MouvementParJour>> getMouvementsParJour(
      {int jours = defaultJours}) async {
    final data = await _api.getList('/rapports/mouvements-par-jour?jours=$jours');
    return data
        .map((e) => MouvementParJour.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Répartition des mouvements par type sur la fenêtre [jours].
  Future<List<MouvementParType>> getMouvementsParType(
      {int jours = defaultJours}) async {
    final data = await _api.getList('/rapports/mouvements-par-type?jours=$jours');
    return data
        .map((e) => MouvementParType.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Top des articles les plus actifs (par défaut : sorties).
  Future<List<TopArticle>> getTopArticles({
    String critere = 'sorties',
    int jours = defaultJours,
    int limit = 10,
  }) async {
    final data = await _api.getList(
        '/rapports/top-articles?critere=$critere&jours=$jours&limit=$limit');
    return data
        .map((e) => TopArticle.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Répartition de la valeur du stock par catégorie (indépendante de la fenêtre).
  Future<List<ValeurParCategorie>> getValeurParCategorie() async {
    final data = await _api.getList('/rapports/valeur-stock-par-categorie');
    return data
        .map((e) => ValeurParCategorie.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Articles sous le seuil mini, triés par criticité (manque décroissant).
  Future<List<ArticleSousSeuil>> getArticlesSousSeuil() async {
    final data = await _api.getList('/rapports/articles-sous-seuil');
    return data
        .map((e) => ArticleSousSeuil.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
