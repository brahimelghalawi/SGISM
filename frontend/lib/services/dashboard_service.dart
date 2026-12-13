import '../models/alerte.dart';
import 'alerte_service.dart';
import 'article_service.dart';
import 'entrepot_service.dart';
import 'stock_service.dart';

/// Indicateurs agrégés affichés sur le tableau de bord.
class DashboardData {
  final int nombreArticles;
  final int nombreEntrepots;
  final int alertesNonLues;
  final double valeurStock;
  final List<Alerte> dernieresAlertes;

  DashboardData({
    required this.nombreArticles,
    required this.nombreEntrepots,
    required this.alertesNonLues,
    required this.valeurStock,
    required this.dernieresAlertes,
  });
}

/// Compose les données du tableau de bord à partir de plusieurs ressources.
class DashboardService {
  final ArticleService _articleService;
  final EntrepotService _entrepotService;
  final StockService _stockService;
  final AlerteService _alerteService;

  DashboardService(
    this._articleService,
    this._entrepotService,
    this._stockService,
    this._alerteService,
  );

  Future<DashboardData> load() async {
    final results = await Future.wait([
      _articleService.getAll(),
      _entrepotService.getAll(),
      _stockService.getAll(),
      _alerteService.getAll(),
    ]);

    final articles = results[0] as List;
    final entrepots = results[1] as List;
    final stocks = results[2] as List;
    final alertes = results[3] as List<Alerte>;

    // Valeur estimée du stock = somme(quantite * prixUnitaire de l'article).
    final prixParArticle = {
      for (final a in articles) a.id: a.prixUnitaire,
    };
    double valeur = 0;
    for (final s in stocks) {
      final prix = prixParArticle[s.articleId] ?? 0;
      valeur += s.quantite * prix;
    }

    final nonLues =
        alertes.where((a) => a.statut == StatutAlerte.nonLue).length;

    return DashboardData(
      nombreArticles: articles.length,
      nombreEntrepots: entrepots.length,
      alertesNonLues: nonLues,
      valeurStock: valeur,
      dernieresAlertes: alertes.take(5).toList(),
    );
  }
}
