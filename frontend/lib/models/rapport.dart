/// Modèles des RAPPORTS & graphiques, alignés sur les DTO backend
/// (`RapportSyntheseResponse`, `MouvementJourPoint`, `MouvementTypePoint`,
/// `TopArticlePoint`, `ValeurCategoriePoint`, `ArticleSousSeuilPoint`).
///
/// Toutes les agrégations sont calculées côté serveur (requêtes GROUP BY) et
/// filtrées par l'entreprise du contexte ; le mobile ne fait que consommer et
/// tracer ces séries prêtes à l'emploi.
library;

import 'mouvement_stock.dart' show TypeMouvement;

/// Vue d'ensemble chiffrée (KPI) — `GET /rapports/synthese`.
class RapportSynthese {
  final int nbArticles;
  final int nbEntrepots;
  final int nbAlertesActives;
  final double valeurStockTotale;
  final int nbArticlesSousSeuil;
  final int nbMouvements30j;

  RapportSynthese({
    required this.nbArticles,
    required this.nbEntrepots,
    required this.nbAlertesActives,
    required this.valeurStockTotale,
    required this.nbArticlesSousSeuil,
    required this.nbMouvements30j,
  });

  factory RapportSynthese.fromJson(Map<String, dynamic> json) {
    return RapportSynthese(
      nbArticles: (json['nbArticles'] as num?)?.toInt() ?? 0,
      nbEntrepots: (json['nbEntrepots'] as num?)?.toInt() ?? 0,
      nbAlertesActives: (json['nbAlertesActives'] as num?)?.toInt() ?? 0,
      valeurStockTotale: (json['valeurStockTotale'] as num?)?.toDouble() ?? 0,
      nbArticlesSousSeuil: (json['nbArticlesSousSeuil'] as num?)?.toInt() ?? 0,
      nbMouvements30j: (json['nbMouvements30j'] as num?)?.toInt() ?? 0,
    );
  }

  /// Vide / sans aucune donnée (toutes les valeurs à zéro).
  bool get isEmpty =>
      nbArticles == 0 &&
      nbEntrepots == 0 &&
      nbAlertesActives == 0 &&
      valeurStockTotale == 0 &&
      nbArticlesSousSeuil == 0 &&
      nbMouvements30j == 0;
}

/// Un point de la série temporelle « mouvements par jour » (entrées vs sorties).
/// `GET /rapports/mouvements-par-jour`.
class MouvementParJour {
  /// Date du point (`yyyy-MM-dd`).
  final DateTime? date;
  final int nbEntrees;
  final int nbSorties;
  final int quantiteEntree;
  final int quantiteSortie;

  MouvementParJour({
    required this.date,
    required this.nbEntrees,
    required this.nbSorties,
    required this.quantiteEntree,
    required this.quantiteSortie,
  });

  factory MouvementParJour.fromJson(Map<String, dynamic> json) {
    return MouvementParJour(
      date: json['date'] != null
          ? DateTime.tryParse(json['date'] as String)
          : null,
      nbEntrees: (json['nbEntrees'] as num?)?.toInt() ?? 0,
      nbSorties: (json['nbSorties'] as num?)?.toInt() ?? 0,
      quantiteEntree: (json['quantiteEntree'] as num?)?.toInt() ?? 0,
      quantiteSortie: (json['quantiteSortie'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Répartition des mouvements pour un type donné (camembert/donut).
/// `GET /rapports/mouvements-par-type`.
class MouvementParType {
  /// `ENTREE` | `SORTIE` | `TRANSFERT` | `AJUSTEMENT`.
  final String type;
  final int nombre;
  final int quantiteTotale;

  MouvementParType({
    required this.type,
    required this.nombre,
    required this.quantiteTotale,
  });

  factory MouvementParType.fromJson(Map<String, dynamic> json) {
    return MouvementParType(
      type: json['type'] as String? ?? '',
      nombre: (json['nombre'] as num?)?.toInt() ?? 0,
      quantiteTotale: (json['quantiteTotale'] as num?)?.toInt() ?? 0,
    );
  }

  /// Type de mouvement typé (pour le libellé localisé).
  TypeMouvement get typeMouvement => TypeMouvement.fromApi(type);
}

/// Un article du classement « top articles » (barres horizontales).
/// `GET /rapports/top-articles`. La signification de [valeur] dépend du critère
/// demandé (nombre de mouvements, quantité sortie ou valeur de stock).
class TopArticle {
  final int? articleId;
  final String articleNom;
  final double valeur;

  TopArticle({
    required this.articleId,
    required this.articleNom,
    required this.valeur,
  });

  factory TopArticle.fromJson(Map<String, dynamic> json) {
    return TopArticle(
      articleId: (json['articleId'] as num?)?.toInt(),
      articleNom: json['articleNom'] as String? ?? '',
      valeur: (json['valeur'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Valeur du stock agrégée pour une catégorie (donut/barres).
/// `GET /rapports/valeur-stock-par-categorie`.
class ValeurParCategorie {
  /// `null` pour le regroupement « Sans catégorie ».
  final int? categorieId;
  final String categorieNom;
  final double valeur;

  ValeurParCategorie({
    required this.categorieId,
    required this.categorieNom,
    required this.valeur,
  });

  factory ValeurParCategorie.fromJson(Map<String, dynamic> json) {
    return ValeurParCategorie(
      categorieId: (json['categorieId'] as num?)?.toInt(),
      categorieNom: json['categorieNom'] as String? ?? '',
      valeur: (json['valeur'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Un article passé sous le seuil mini (« à réapprovisionner »), trié par
/// criticité (manque décroissant). `GET /rapports/articles-sous-seuil`.
class ArticleSousSeuil {
  final int? articleId;
  final String articleNom;
  final int stockTotal;
  final int seuilMin;

  /// Quantité manquante pour revenir au seuil (`seuilMin - stockTotal`, > 0).
  final int manque;

  ArticleSousSeuil({
    required this.articleId,
    required this.articleNom,
    required this.stockTotal,
    required this.seuilMin,
    required this.manque,
  });

  factory ArticleSousSeuil.fromJson(Map<String, dynamic> json) {
    return ArticleSousSeuil(
      articleId: (json['articleId'] as num?)?.toInt(),
      articleNom: json['articleNom'] as String? ?? '',
      stockTotal: (json['stockTotal'] as num?)?.toInt() ?? 0,
      seuilMin: (json['seuilMin'] as num?)?.toInt() ?? 0,
      manque: (json['manque'] as num?)?.toInt() ?? 0,
    );
  }

  /// Ratio de rupture (0 = au seuil, 1 = stock nul) pour graduer la criticité.
  double get ratioManque {
    if (seuilMin <= 0) return stockTotal <= 0 ? 1 : 0;
    return (manque / seuilMin).clamp(0.0, 1.0);
  }
}
