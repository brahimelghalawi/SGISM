/// Entreprise (locataire / tenant du système multi-entreprise).
class Entreprise {
  final int? id;
  final String nom;
  final String? adresse;
  final String? telephone;
  final String? email;
  final DateTime? dateCreation;
  final String? statut;

  Entreprise({
    this.id,
    required this.nom,
    this.adresse,
    this.telephone,
    this.email,
    this.dateCreation,
    this.statut,
  });

  factory Entreprise.fromJson(Map<String, dynamic> json) {
    return Entreprise(
      id: json['id'] as int?,
      nom: json['nom'] as String? ?? '',
      adresse: json['adresse'] as String?,
      telephone: json['telephone'] as String?,
      email: json['email'] as String?,
      dateCreation: json['dateCreation'] != null
          ? DateTime.tryParse(json['dateCreation'] as String)
          : null,
      statut: json['statut'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'adresse': adresse,
      'telephone': telephone,
      'email': email,
      'statut': statut,
    };
  }
}
