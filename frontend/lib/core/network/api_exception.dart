import '../constants/api_config.dart';

/// Exception levée par [ApiService] en cas d'erreur réseau ou HTTP.
class ApiException implements Exception {
  final String message;

  /// Code HTTP si le serveur a répondu (400, 404, 500…), sinon `null`.
  final int? statusCode;

  /// `true` si la requête n'a jamais atteint le serveur
  /// (serveur éteint, mauvais WiFi, IP changée, timeout…).
  final bool isNetworkError;

  /// Message métier renvoyé par le backend (champ `message` du corps d'erreur),
  /// p.ex. « Stock insuffisant… » ou « source = destination ». `null` si le
  /// serveur n'a pas fourni de message exploitable.
  final String? serverMessage;

  /// Code métier STABLE renvoyé par le backend (champ `code` du corps d'erreur),
  /// indépendant de la langue (ex : `USER_HAS_HISTORY`, `LAST_ADMIN`). Permet au
  /// client d'afficher un message localisé. `null` si absent.
  final String? serverCode;

  ApiException(this.message,
      {this.statusCode,
      this.isNetworkError = false,
      this.serverMessage,
      this.serverCode});

  /// Message convivial prêt à afficher à l'utilisateur.
  String get userMessage {
    if (isNetworkError || statusCode == null) {
      return "Impossible de joindre le serveur.\n\n"
          "Causes possibles :\n"
          "• Le backend n'est pas démarré sur le PC.\n"
          "• Le téléphone et le PC ne sont pas sur le même WiFi.\n"
          "• L'adresse du serveur a changé (IP du PC).\n\n"
          "Serveur visé : ${ApiConfig.baseUrl}";
    }
    switch (statusCode) {
      case 400:
        return "Requête invalide. Vérifie les champs saisis.";
      case 401:
      case 403:
        return "Accès non autorisé.";
      case 404:
        return "Ressource introuvable.";
      case 500:
        return "Erreur interne du serveur.";
      default:
        return message;
    }
  }

  @override
  String toString() => "ApiException($statusCode): $message";
}
