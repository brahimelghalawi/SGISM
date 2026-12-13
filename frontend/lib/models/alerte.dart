/// Statut d'une alerte (aligné sur l'enum backend StatutAlerte).
enum StatutAlerte {
  nonLue('NON_LUE', 'Non lue'),
  lue('LUE', 'Lue');

  final String apiValue;
  final String label;
  const StatutAlerte(this.apiValue, this.label);

  static StatutAlerte fromApi(String? value) {
    return StatutAlerte.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => StatutAlerte.nonLue,
    );
  }
}

/// Alerte de stock (seuil atteint, rupture...).
class Alerte {
  final int? id;
  final String? type;
  final String? message;
  final DateTime? dateCreation;
  final StatutAlerte statut;
  final int? articleId;
  final String? articleDesignation;
  final int? entrepriseId;

  Alerte({
    this.id,
    this.type,
    this.message,
    this.dateCreation,
    this.statut = StatutAlerte.nonLue,
    this.articleId,
    this.articleDesignation,
    this.entrepriseId,
  });

  factory Alerte.fromJson(Map<String, dynamic> json) {
    return Alerte(
      id: json['id'] as int?,
      type: json['type'] as String?,
      message: json['message'] as String?,
      dateCreation: json['dateCreation'] != null
          ? DateTime.tryParse(json['dateCreation'] as String)
          : null,
      statut: StatutAlerte.fromApi(json['statut'] as String?),
      articleId: json['articleId'] as int?,
      articleDesignation: json['articleDesignation'] as String?,
      entrepriseId: json['entrepriseId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'message': message,
      'statut': statut.apiValue,
      'articleId': articleId,
      'entrepriseId': entrepriseId,
    };
  }
}
