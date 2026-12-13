/// Type de mouvement de stock (aligné sur l'enum backend TypeMouvement).
enum TypeMouvement {
  entree('ENTREE', 'Entrée'),
  sortie('SORTIE', 'Sortie'),
  transfert('TRANSFERT', 'Transfert'),
  ajustement('AJUSTEMENT', 'Ajustement');

  final String apiValue;
  final String label;
  const TypeMouvement(this.apiValue, this.label);

  static TypeMouvement fromApi(String? value) {
    return TypeMouvement.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => TypeMouvement.entree,
    );
  }
}

/// Mouvement de stock : entrée, sortie, transfert ou ajustement.
class MouvementStock {
  final int? id;

  /// Numéro de référence lisible (ex. MVT-2026-0001) ; `null` pour les anciens
  /// mouvements créés avant l'ajout du champ côté backend.
  final String? reference;
  final TypeMouvement type;
  final int quantite;
  final DateTime? dateMouvement;
  final String? motif;
  final int? articleId;
  final String? articleDesignation;
  final int? entrepotId;
  final String? entrepotNom;

  /// Entrepôt de destination (TRANSFERT uniquement) — `null` pour les autres types.
  final int? entrepotDestinationId;
  final String? entrepotDestinationNom;
  final int? utilisateurId;
  final int? entrepriseId;

  MouvementStock({
    this.id,
    this.reference,
    this.type = TypeMouvement.entree,
    this.quantite = 0,
    this.dateMouvement,
    this.motif,
    this.articleId,
    this.articleDesignation,
    this.entrepotId,
    this.entrepotNom,
    this.entrepotDestinationId,
    this.entrepotDestinationNom,
    this.utilisateurId,
    this.entrepriseId,
  });

  factory MouvementStock.fromJson(Map<String, dynamic> json) {
    return MouvementStock(
      id: json['id'] as int?,
      reference: json['reference'] as String?,
      type: TypeMouvement.fromApi(json['type'] as String?),
      quantite: (json['quantite'] as num?)?.toInt() ?? 0,
      dateMouvement: json['dateMouvement'] != null
          ? DateTime.tryParse(json['dateMouvement'] as String)
          : null,
      motif: json['motif'] as String?,
      articleId: json['articleId'] as int?,
      articleDesignation: json['articleDesignation'] as String?,
      entrepotId: json['entrepotId'] as int?,
      entrepotNom: json['entrepotNom'] as String?,
      entrepotDestinationId: json['entrepotDestinationId'] as int?,
      entrepotDestinationNom: json['entrepotDestinationNom'] as String?,
      utilisateurId: json['utilisateurId'] as int?,
      entrepriseId: json['entrepriseId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.apiValue,
      'quantite': quantite,
      'dateMouvement': (dateMouvement ?? DateTime.now()).toIso8601String(),
      'motif': motif,
      'articleId': articleId,
      'entrepotId': entrepotId,
      'entrepotDestinationId': entrepotDestinationId,
      'utilisateurId': utilisateurId,
      'entrepriseId': entrepriseId,
    };
  }
}
