/// Modèles de PRÉVISION (consommation & rupture), alignés sur les DTO backend
/// `PrevisionArticleResponse`, `PrevisionResumeResponse` et `HistoriqueConsoPoint`.
///
/// Les prévisions sont calculées À LA VOLÉE côté serveur à partir de l'historique
/// des SORTIES ; aucune donnée n'est persistée. Les champs `joursAvantRupture` et
/// `dateRuptureEstimee` sont `null` lorsque la consommation moyenne est nulle.
library;

/// Indicateur de confiance de la prévision (enum backend renvoyé en chaîne).
enum Fiabilite {
  faible('FAIBLE'),
  moyenne('MOYENNE'),
  bonne('BONNE');

  final String apiValue;
  const Fiabilite(this.apiValue);

  static Fiabilite fromApi(String? value) => Fiabilite.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => Fiabilite.faible,
      );
}

/// Statut de risque d'un article, calculé côté backend pour le tableau de
/// synthèse (« articles à risque »).
enum RisqueStatut {
  /// Stock épuisé (stockActuel <= 0).
  rupture('RUPTURE'),

  /// Rupture imminente (sous le seuil mini OU <= 7 jours avant rupture).
  critique('CRITIQUE'),

  /// À surveiller (<= 30 jours avant rupture).
  aSurveiller('A_SURVEILLER'),

  /// Situation saine.
  ok('OK');

  final String apiValue;
  const RisqueStatut(this.apiValue);

  static RisqueStatut fromApi(String? value) => RisqueStatut.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => RisqueStatut.ok,
      );
}

/// Un point de la série hebdomadaire de consommation (pour le graphique).
class HistoriqueConsoPoint {
  /// Date de début de la semaine (ISO `yyyy-MM-dd`).
  final DateTime? periode;

  /// Quantité totale sortie sur la semaine.
  final int quantite;

  HistoriqueConsoPoint({required this.periode, required this.quantite});

  factory HistoriqueConsoPoint.fromJson(Map<String, dynamic> json) {
    return HistoriqueConsoPoint(
      periode: json['periode'] != null
          ? DateTime.tryParse(json['periode'] as String)
          : null,
      quantite: (json['quantite'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Prévision détaillée d'un article (endpoint `/previsions/article/{id}`).
class Prevision {
  final int? articleId;
  final String articleNom;
  final int stockActuel;
  final int seuilMin;
  final int fenetreJours;
  final int nombreSorties;
  final int consommationTotale;
  final double consommationMoyenneJournaliere;
  final double consommationMoyenneHebdo;

  /// `null` si consommation nulle.
  final int? joursAvantRupture;

  /// `null` si consommation nulle.
  final DateTime? dateRuptureEstimee;
  final int quantiteReapproSuggeree;
  final Fiabilite fiabilite;
  final List<HistoriqueConsoPoint> historiqueConso;

  Prevision({
    this.articleId,
    required this.articleNom,
    required this.stockActuel,
    required this.seuilMin,
    required this.fenetreJours,
    required this.nombreSorties,
    required this.consommationTotale,
    required this.consommationMoyenneJournaliere,
    required this.consommationMoyenneHebdo,
    this.joursAvantRupture,
    this.dateRuptureEstimee,
    required this.quantiteReapproSuggeree,
    required this.fiabilite,
    required this.historiqueConso,
  });

  factory Prevision.fromJson(Map<String, dynamic> json) {
    final histo = (json['historiqueConso'] as List<dynamic>?) ?? const [];
    return Prevision(
      articleId: json['articleId'] as int?,
      articleNom: json['articleNom'] as String? ?? '',
      stockActuel: (json['stockActuel'] as num?)?.toInt() ?? 0,
      seuilMin: (json['seuilMin'] as num?)?.toInt() ?? 0,
      fenetreJours: (json['fenetreJours'] as num?)?.toInt() ?? 0,
      nombreSorties: (json['nombreSorties'] as num?)?.toInt() ?? 0,
      consommationTotale: (json['consommationTotale'] as num?)?.toInt() ?? 0,
      consommationMoyenneJournaliere:
          (json['consommationMoyenneJournaliere'] as num?)?.toDouble() ?? 0,
      consommationMoyenneHebdo:
          (json['consommationMoyenneHebdo'] as num?)?.toDouble() ?? 0,
      joursAvantRupture: (json['joursAvantRupture'] as num?)?.toInt(),
      dateRuptureEstimee: json['dateRuptureEstimee'] != null
          ? DateTime.tryParse(json['dateRuptureEstimee'] as String)
          : null,
      quantiteReapproSuggeree:
          (json['quantiteReapproSuggeree'] as num?)?.toInt() ?? 0,
      fiabilite: Fiabilite.fromApi(json['fiabilite'] as String?),
      historiqueConso: histo
          .map((e) => HistoriqueConsoPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Vrai si l'historique ne permet pas une prévision fiable
  /// (consommation nulle ou fiabilité FAIBLE).
  bool get donneesInsuffisantes =>
      consommationMoyenneJournaliere <= 0 || fiabilite == Fiabilite.faible;

  /// Vrai si le graphique dispose d'au moins une valeur non nulle à tracer.
  bool get aHistorique => historiqueConso.any((p) => p.quantite > 0);
}

/// Résumé de prévision d'un article pour la liste « articles à risque »
/// (endpoint `/previsions/resume`).
class PrevisionResume {
  final int? articleId;
  final String articleNom;
  final int stockActuel;
  final int seuilMin;
  final double consommationMoyenneJournaliere;
  final int? joursAvantRupture;
  final DateTime? dateRuptureEstimee;
  final Fiabilite fiabilite;
  final RisqueStatut statut;

  PrevisionResume({
    this.articleId,
    required this.articleNom,
    required this.stockActuel,
    required this.seuilMin,
    required this.consommationMoyenneJournaliere,
    this.joursAvantRupture,
    this.dateRuptureEstimee,
    required this.fiabilite,
    required this.statut,
  });

  factory PrevisionResume.fromJson(Map<String, dynamic> json) {
    return PrevisionResume(
      articleId: json['articleId'] as int?,
      articleNom: json['articleNom'] as String? ?? '',
      stockActuel: (json['stockActuel'] as num?)?.toInt() ?? 0,
      seuilMin: (json['seuilMin'] as num?)?.toInt() ?? 0,
      consommationMoyenneJournaliere:
          (json['consommationMoyenneJournaliere'] as num?)?.toDouble() ?? 0,
      joursAvantRupture: (json['joursAvantRupture'] as num?)?.toInt(),
      dateRuptureEstimee: json['dateRuptureEstimee'] != null
          ? DateTime.tryParse(json['dateRuptureEstimee'] as String)
          : null,
      fiabilite: Fiabilite.fromApi(json['fiabilite'] as String?),
      statut: RisqueStatut.fromApi(json['statut'] as String?),
    );
  }

  /// Vrai si les données sont insuffisantes pour une prévision fiable.
  bool get donneesInsuffisantes =>
      consommationMoyenneJournaliere <= 0 || fiabilite == Fiabilite.faible;

  /// Niveau de risque effectif AFFICHÉ (combine le statut backend et la
  /// fiabilité) : un article « OK » mais sans historique fiable bascule en
  /// « données insuffisantes » plutôt que d'afficher un faux vert rassurant.
  RisqueAffiche get risqueAffiche {
    switch (statut) {
      case RisqueStatut.rupture:
        return RisqueAffiche.rupture;
      case RisqueStatut.critique:
        return RisqueAffiche.imminente;
      case RisqueStatut.aSurveiller:
        return RisqueAffiche.aSurveiller;
      case RisqueStatut.ok:
        return donneesInsuffisantes
            ? RisqueAffiche.insuffisant
            : RisqueAffiche.ok;
    }
  }
}

/// Niveau de risque tel qu'affiché dans la liste (badge + ordre de tri).
/// L'ordre de déclaration sert de priorité de tri (le plus urgent en premier).
enum RisqueAffiche {
  rupture,
  imminente,
  aSurveiller,
  ok,
  insuffisant,
}
