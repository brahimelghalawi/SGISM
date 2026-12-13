/// Statistiques GLOBALES de la plateforme (SUPER_ADMIN).
/// Données agrégées non sensibles : aucun détail métier d'une entreprise.
class AdminStats {
  final int nbEntreprises;
  final int nbEntreprisesActives;
  final int nbUtilisateurs;

  AdminStats({
    required this.nbEntreprises,
    required this.nbEntreprisesActives,
    required this.nbUtilisateurs,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      nbEntreprises: (json['nbEntreprises'] as num?)?.toInt() ?? 0,
      nbEntreprisesActives: (json['nbEntreprisesActives'] as num?)?.toInt() ?? 0,
      nbUtilisateurs: (json['nbUtilisateurs'] as num?)?.toInt() ?? 0,
    );
  }
}
