/// Quantité d'un article dans un entrepôt donné.
class Stock {
  final int? id;
  final int? articleId;
  final String? articleDesignation;
  final int? entrepotId;
  final String? entrepotNom;
  final int quantite;

  Stock({
    this.id,
    this.articleId,
    this.articleDesignation,
    this.entrepotId,
    this.entrepotNom,
    this.quantite = 0,
  });

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      id: json['id'] as int?,
      articleId: json['articleId'] as int?,
      articleDesignation: json['articleDesignation'] as String?,
      entrepotId: json['entrepotId'] as int?,
      entrepotNom: json['entrepotNom'] as String?,
      quantite: (json['quantite'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'articleId': articleId,
      'entrepotId': entrepotId,
      'quantite': quantite,
    };
  }
}
