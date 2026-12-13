/// Article du catalogue (entité métier centrale).
class Article {
  final int? id;
  final String? reference;
  final String designation;
  final String? description;
  final String? unite;
  final double prixUnitaire;
  final String? codeBarre;
  final int seuilMin;
  final String? imageUrl;
  final int? categorieId;
  final String? categorieNom;
  final int? entrepriseId;

  /// Entrepôt de rattachement (utilisé uniquement à la création).
  final int? entrepotId;

  /// Quantité initiale placée dans l'entrepôt (utilisée uniquement à la création).
  final int quantiteInitiale;

  Article({
    this.id,
    this.reference,
    required this.designation,
    this.description,
    this.unite,
    this.prixUnitaire = 0,
    this.codeBarre,
    this.seuilMin = 0,
    this.imageUrl,
    this.categorieId,
    this.categorieNom,
    this.entrepriseId,
    this.entrepotId,
    this.quantiteInitiale = 0,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as int?,
      reference: json['reference'] as String?,
      designation: json['designation'] as String? ?? '',
      description: json['description'] as String?,
      unite: json['unite'] as String?,
      prixUnitaire: (json['prixUnitaire'] as num?)?.toDouble() ?? 0,
      codeBarre: json['codeBarre'] as String?,
      seuilMin: (json['seuilMin'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      categorieId: json['categorieId'] as int?,
      categorieNom: json['categorieNom'] as String?,
      entrepriseId: json['entrepriseId'] as int?,
    );
  }

  /// Corps de requête attendu par l'API (ArticleRequest).
  Map<String, dynamic> toJson() {
    return {
      'reference': reference,
      'designation': designation,
      'description': description,
      'unite': unite,
      'prixUnitaire': prixUnitaire,
      'codeBarre': codeBarre,
      'seuilMin': seuilMin,
      'imageUrl': imageUrl,
      'categorieId': categorieId,
      'entrepriseId': entrepriseId,
      'entrepotId': entrepotId,
      'quantiteInitiale': quantiteInitiale,
    };
  }
}
