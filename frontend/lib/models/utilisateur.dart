/// Rôle d'un utilisateur (aligné sur l'enum backend Role).
enum Role {
  superAdmin('SUPER_ADMIN', 'Super administrateur'),
  admin('ADMIN', 'Administrateur'),
  gestionnaire('GESTIONNAIRE', 'Gestionnaire'),
  magasinier('MAGASINIER', 'Magasinier'),
  decideur('DECIDEUR', 'Décideur');

  final String apiValue;
  final String label;
  const Role(this.apiValue, this.label);

  static Role fromApi(String? value) {
    return Role.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => Role.magasinier,
    );
  }
}

/// Utilisateur de la plateforme.
class Utilisateur {
  final int? id;
  final String nom;
  final String? prenom;
  final String? email;
  final Role role;
  final bool actif;
  final int? entrepriseId;

  Utilisateur({
    this.id,
    required this.nom,
    this.prenom,
    this.email,
    this.role = Role.magasinier,
    this.actif = true,
    this.entrepriseId,
  });

  String get nomComplet =>
      [prenom, nom].where((e) => e != null && e.isNotEmpty).join(' ');

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'] as int?,
      nom: json['nom'] as String? ?? '',
      prenom: json['prenom'] as String?,
      email: json['email'] as String?,
      role: Role.fromApi(json['role'] as String?),
      actif: json['actif'] as bool? ?? true,
      entrepriseId: json['entrepriseId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'role': role.apiValue,
      'actif': actif,
      'entrepriseId': entrepriseId,
    };
  }
}
