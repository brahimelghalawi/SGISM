import 'utilisateur.dart' show Role;

/// Utilisateur authentifié (réponse de /api/auth/login et /api/auth/me).
class AuthUser {
  final int? userId;
  final String nom;
  final String? prenom;
  final String? email;
  final Role role;
  final int? entrepriseId;
  final String? entrepriseNom;

  AuthUser({
    this.userId,
    required this.nom,
    this.prenom,
    this.email,
    required this.role,
    this.entrepriseId,
    this.entrepriseNom,
  });

  String get nomComplet =>
      [prenom, nom].where((e) => e != null && e.isNotEmpty).join(' ').trim();

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      userId: json['userId'] as int?,
      nom: json['nom'] as String? ?? '',
      prenom: json['prenom'] as String?,
      email: json['email'] as String?,
      role: Role.fromApi(json['role'] as String?),
      entrepriseId: json['entrepriseId'] as int?,
      entrepriseNom: json['entrepriseNom'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'role': role.apiValue,
        'entrepriseId': entrepriseId,
        'entrepriseNom': entrepriseNom,
      };
}
