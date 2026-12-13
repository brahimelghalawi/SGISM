/// Ligne de comptage d'un inventaire : un article, sa quantité théorique
/// (stock connu au démarrage), la quantité physique comptée et l'écart.
///
/// [quantitePhysique] et [ecart] sont `null` tant que la ligne n'a pas été
/// saisie (le backend ne les calcule qu'après comptage).
class LigneInventaire {
  final int? id;
  final int? inventaireId;
  final int? articleId;
  final String? articleDesignation;
  final int quantiteTheorique;
  final int? quantitePhysique;
  final int? ecart;
  final int? entrepriseId;

  LigneInventaire({
    this.id,
    this.inventaireId,
    this.articleId,
    this.articleDesignation,
    this.quantiteTheorique = 0,
    this.quantitePhysique,
    this.ecart,
    this.entrepriseId,
  });

  /// Ligne effectivement comptée (quantité physique saisie).
  bool get comptee => quantitePhysique != null;

  /// Présente un écart non nul (uniquement pertinent si [comptee]).
  bool get aEcart => ecart != null && ecart != 0;

  factory LigneInventaire.fromJson(Map<String, dynamic> json) {
    return LigneInventaire(
      id: json['id'] as int?,
      inventaireId: json['inventaireId'] as int?,
      articleId: json['articleId'] as int?,
      articleDesignation: json['articleDesignation'] as String?,
      quantiteTheorique: (json['quantiteTheorique'] as num?)?.toInt() ?? 0,
      quantitePhysique: (json['quantitePhysique'] as num?)?.toInt(),
      ecart: (json['ecart'] as num?)?.toInt(),
      entrepriseId: json['entrepriseId'] as int?,
    );
  }
}
