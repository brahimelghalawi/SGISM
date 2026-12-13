/// Catégorie d'articles (peut être hiérarchique via [parentId]).
class Categorie {
  final int? id;
  final String nom;
  final String? description;
  final int? parentId;
  final int? entrepriseId;

  Categorie({
    this.id,
    required this.nom,
    this.description,
    this.parentId,
    this.entrepriseId,
  });

  factory Categorie.fromJson(Map<String, dynamic> json) {
    return Categorie(
      id: json['id'] as int?,
      nom: json['nom'] as String? ?? '',
      description: json['description'] as String?,
      parentId: json['parentId'] as int?,
      entrepriseId: json['entrepriseId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'description': description,
      'parentId': parentId,
      'entrepriseId': entrepriseId,
    };
  }
}
