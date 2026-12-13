import '../../l10n/app_localizations.dart';
import '../../models/alerte.dart';
import '../../models/mouvement_stock.dart';
import '../../models/prevision.dart';
import '../../models/utilisateur.dart';
import '../constants/api_config.dart';
import '../network/api_exception.dart';

/// Libellé localisé d'un rôle utilisateur.
String roleLabel(AppLocalizations l, Role role) {
  switch (role) {
    case Role.superAdmin:
      return l.roleSuperAdmin;
    case Role.admin:
      return l.roleAdmin;
    case Role.gestionnaire:
      return l.roleGestionnaire;
    case Role.magasinier:
      return l.roleMagasinier;
    case Role.decideur:
      return l.roleDecideur;
  }
}

/// Libellé localisé d'un type de mouvement de stock.
String typeMouvementLabel(AppLocalizations l, TypeMouvement type) {
  switch (type) {
    case TypeMouvement.entree:
      return l.typeEntree;
    case TypeMouvement.sortie:
      return l.typeSortie;
    case TypeMouvement.transfert:
      return l.typeTransfert;
    case TypeMouvement.ajustement:
      return l.typeAjustement;
  }
}

/// Libellé localisé du statut d'une alerte.
String statutAlerteLabel(AppLocalizations l, StatutAlerte statut) {
  switch (statut) {
    case StatutAlerte.nonLue:
      return l.statutNonLue;
    case StatutAlerte.lue:
      return l.statutLue;
  }
}

/// Libellé localisé de la fiabilité d'une prévision.
String fiabiliteLabel(AppLocalizations l, Fiabilite f) {
  switch (f) {
    case Fiabilite.faible:
      return l.previsionReliabilityLow;
    case Fiabilite.moyenne:
      return l.previsionReliabilityMedium;
    case Fiabilite.bonne:
      return l.previsionReliabilityGood;
  }
}

/// Libellé localisé du niveau de risque affiché dans la liste des prévisions.
String risqueAfficheLabel(AppLocalizations l, RisqueAffiche r) {
  switch (r) {
    case RisqueAffiche.rupture:
      return l.previsionRiskRupture;
    case RisqueAffiche.imminente:
      return l.previsionRiskImminent;
    case RisqueAffiche.aSurveiller:
      return l.previsionRiskWatch;
    case RisqueAffiche.ok:
      return l.previsionRiskOk;
    case RisqueAffiche.insuffisant:
      return l.previsionRiskInsufficient;
  }
}

/// Message d'erreur localisé prêt à afficher pour n'importe quelle exception.
String localizedError(AppLocalizations l, Object error) {
  if (error is ApiException) {
    if (error.isNetworkError || error.statusCode == null) {
      return l.apiServerUnreachable(ApiConfig.baseUrl);
    }
    switch (error.statusCode) {
      case 400:
        // Le backend renvoie un message métier explicite (stock insuffisant,
        // source = destination…) : on l'affiche pour que l'utilisateur comprenne.
        return error.serverMessage ?? l.apiBadRequest;
      case 401:
      case 403:
        return l.apiUnauthorized;
      case 404:
        return l.apiNotFound;
      case 409:
        // Conflit métier : message localisé selon le code stable renvoyé par le
        // backend ; à défaut, le message serveur, puis un libellé générique.
        switch (error.serverCode) {
          case 'USER_HAS_HISTORY':
            return l.cannotDeleteUserHistory;
          case 'LAST_ADMIN':
            return l.cannotDeleteLastAdmin;
          default:
            return error.serverMessage ?? l.genericError;
        }
      case 500:
        return l.apiServerError;
      default:
        return error.message;
    }
  }
  return l.genericError;
}
