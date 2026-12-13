/// Entrepôt (lieu de stockage).
class Entrepot {
  final int? id;
  final String nom;
  final String? adresse;
  final String? responsable;
  final int? entrepriseId;

  Entrepot({
    this.id,
    required this.nom,
    this.adresse,
    this.responsable,
    this.entrepriseId,
  });

  factory Entrepot.fromJson(Map<String, dynamic> json) {
    return Entrepot(
      id: json['id'] as int?,
      nom: json['nom'] as String? ?? '',
      adresse: json['adresse'] as String?,
      responsable: json['responsable'] as String?,
      entrepriseId: json['entrepriseId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'adresse': adresse,
      'responsable': responsable,
      'entrepriseId': entrepriseId,
    };
  }
}
