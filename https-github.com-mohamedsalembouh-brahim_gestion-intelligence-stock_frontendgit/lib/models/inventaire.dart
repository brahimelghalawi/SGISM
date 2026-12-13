import 'ligne_inventaire.dart';

/// Statut d'un inventaire (aligné sur l'enum backend StatutInventaire).
enum StatutInventaire {
  enCours('EN_COURS', 'En cours'),
  cloture('CLOTURE', 'Clôturé');

  final String apiValue;
  final String label;
  const StatutInventaire(this.apiValue, this.label);

  static StatutInventaire fromApi(String? value) {
    return StatutInventaire.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => StatutInventaire.enCours,
    );
  }
}

/// Inventaire d'un entrepôt à une date donnée.
class Inventaire {
  final int? id;
  final DateTime? dateInventaire;
  final StatutInventaire statut;
  final int? entrepotId;
  final String? entrepotNom;
  final int? utilisateurId;
  final int? entrepriseId;

  /// Lignes de comptage (renseignées par GET /{id} et /demarrer ; vide en liste).
  final List<LigneInventaire> lignes;

  Inventaire({
    this.id,
    this.dateInventaire,
    this.statut = StatutInventaire.enCours,
    this.entrepotId,
    this.entrepotNom,
    this.utilisateurId,
    this.entrepriseId,
    this.lignes = const [],
  });

  bool get enCours => statut == StatutInventaire.enCours;

  /// Nombre de lignes comptées présentant un écart non nul.
  int get nombreEcarts => lignes.where((l) => l.comptee && l.aEcart).length;

  factory Inventaire.fromJson(Map<String, dynamic> json) {
    final lignesJson = json['lignes'] as List<dynamic>?;
    return Inventaire(
      id: json['id'] as int?,
      dateInventaire: json['dateInventaire'] != null
          ? DateTime.tryParse(json['dateInventaire'] as String)
          : null,
      statut: StatutInventaire.fromApi(json['statut'] as String?),
      entrepotId: json['entrepotId'] as int?,
      entrepotNom: json['entrepotNom'] as String?,
      utilisateurId: json['utilisateurId'] as int?,
      entrepriseId: json['entrepriseId'] as int?,
      lignes: lignesJson == null
          ? const []
          : lignesJson
              .map((e) => LigneInventaire.fromJson(e as Map<String, dynamic>))
              .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dateInventaire': dateInventaire?.toIso8601String().split('T').first,
      'statut': statut.apiValue,
      'entrepotId': entrepotId,
      'utilisateurId': utilisateurId,
      'entrepriseId': entrepriseId,
    };
  }
}

/// Récapitulatif renvoyé par POST /api/inventaires/{id}/cloturer.
class ClotureResume {
  final int nombreLignes;
  final int nombreLignesComptees;
  final int nombreEcarts;
  final int nombreAjustements;

  ClotureResume({
    this.nombreLignes = 0,
    this.nombreLignesComptees = 0,
    this.nombreEcarts = 0,
    this.nombreAjustements = 0,
  });

  factory ClotureResume.fromJson(Map<String, dynamic> json) {
    return ClotureResume(
      nombreLignes: (json['nombreLignes'] as num?)?.toInt() ?? 0,
      nombreLignesComptees: (json['nombreLignesComptees'] as num?)?.toInt() ?? 0,
      nombreEcarts: (json['nombreEcarts'] as num?)?.toInt() ?? 0,
      nombreAjustements: (json['nombreAjustements'] as num?)?.toInt() ?? 0,
    );
  }
}
