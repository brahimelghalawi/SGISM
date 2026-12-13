import '../core/network/api_service.dart';
import '../models/inventaire.dart';
import '../models/ligne_inventaire.dart';

/// Accès REST aux inventaires (/api/inventaires) — logique de comptage physique.
class InventaireService {
  final ApiService _api;
  InventaireService(this._api);

  /// Liste des inventaires (filtrée par entreprise du token côté backend).
  Future<List<Inventaire>> getAll() async {
    final data = await _api.getList('/inventaires');
    final list = data
        .map((e) => Inventaire.fromJson(e as Map<String, dynamic>))
        .toList();
    // Plus récent en premier.
    list.sort((a, b) => (b.dateInventaire ?? DateTime(2000))
        .compareTo(a.dateInventaire ?? DateTime(2000)));
    return list;
  }

  /// Inventaire complet avec ses lignes.
  Future<Inventaire> getById(int id) async {
    final data = await _api.getObject('/inventaires/$id');
    return Inventaire.fromJson(data);
  }

  /// Démarre un inventaire sur un entrepôt : crée la session EN_COURS et
  /// pré-remplit les lignes depuis le stock actuel. Renvoie l'inventaire + lignes.
  Future<Inventaire> demarrer(int entrepotId) async {
    final data =
        await _api.post('/inventaires/demarrer', {'entrepotId': entrepotId});
    return Inventaire.fromJson(data);
  }

  /// Saisit/met à jour la quantité physique d'une ligne (recalcule l'écart).
  Future<LigneInventaire> saisirLigne(
      int inventaireId, int ligneId, int quantitePhysique) async {
    final data = await _api.put(
      '/inventaires/$inventaireId/lignes/$ligneId',
      {'quantitePhysique': quantitePhysique},
    );
    return LigneInventaire.fromJson(data);
  }

  /// Ajoute une ligne pour un article non listé au démarrage (théorique = 0).
  Future<LigneInventaire> ajouterLigne(
      int inventaireId, int articleId, int quantitePhysique) async {
    final data = await _api.post(
      '/inventaires/$inventaireId/lignes',
      {'articleId': articleId, 'quantitePhysique': quantitePhysique},
    );
    return LigneInventaire.fromJson(data);
  }

  /// Clôture l'inventaire : applique les ajustements de stock, déclenche les
  /// alertes, passe à CLOTURE. Renvoie le récapitulatif.
  Future<ClotureResume> cloturer(int inventaireId) async {
    final data = await _api.post('/inventaires/$inventaireId/cloturer', {});
    return ClotureResume.fromJson(data);
  }
}
