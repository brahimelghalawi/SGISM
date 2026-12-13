import '../core/network/api_service.dart';
import '../models/prevision.dart';

/// Accès REST aux prévisions (/api/previsions).
///
/// Deux endpoints de calcul à la volée sont consommés :
/// - `GET /previsions/article/{id}?jours=` → prévision détaillée d'un article ;
/// - `GET /previsions/resume?jours=`       → résumé « articles à risque ».
class PrevisionService {
  final ApiService _api;
  PrevisionService(this._api);

  /// Fenêtre d'analyse par défaut (alignée sur le backend : 90 jours).
  static const int defaultJours = 90;

  /// Prévision détaillée d'un article.
  Future<Prevision> getPrevisionArticle(int articleId,
      {int jours = defaultJours}) async {
    final data =
        await _api.getObject('/previsions/article/$articleId?jours=$jours');
    return Prevision.fromJson(data);
  }

  /// Résumé des prévisions de tous les articles de l'entreprise courante,
  /// trié par risque décroissant (les plus urgents en tête).
  Future<List<PrevisionResume>> getPrevisions(
      {int jours = defaultJours}) async {
    final data = await _api.getList('/previsions/resume?jours=$jours');
    final list = data
        .map((e) => PrevisionResume.fromJson(e as Map<String, dynamic>))
        .toList();
    list.sort((a, b) {
      // 1) priorité de risque (rupture > imminente > à surveiller > ok > insuffisant)
      final byRisk =
          a.risqueAffiche.index.compareTo(b.risqueAffiche.index);
      if (byRisk != 0) return byRisk;
      // 2) à risque égal, le moins de jours avant rupture d'abord (null en dernier).
      final ja = a.joursAvantRupture ?? 1 << 30;
      final jb = b.joursAvantRupture ?? 1 << 30;
      return ja.compareTo(jb);
    });
    return list;
  }
}
