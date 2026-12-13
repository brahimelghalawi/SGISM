import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

/// Configuration centrale de l'API REST (backend Spring Boot `stock-service`).
///
/// ┌─────────────────────────────────────────────────────────────────┐
/// │  Choisis TON cas ci-dessous (un seul réglage à changer).         │
/// └─────────────────────────────────────────────────────────────────┘
///
/// CAS A — Téléphone PHYSIQUE branché en USB (via `adb reverse`)
///     pcWifiIp = null  ET  useAdbReverse = true
///     (lance une fois : adb reverse tcp:8080 tcp:8080)
///
/// CAS B — Téléphone PHYSIQUE en WiFi (même réseau que le PC)  ← actuel
///     pcWifiIp = "192.168.x.x"   (mets l'IP WiFi de ton PC)
///     Trouver l'IP : `ipconfig` → « Carte sans fil Wi-Fi » → IPv4.
///
/// CAS C — Émulateur Android
///     pcWifiIp = null  ET  useAdbReverse = false   (utilise 10.0.2.2)
class ApiConfig {
  ApiConfig._();

  // ╔═══════════════════════════════════════════════════════════════════╗
  // ║  👉 METTRE L'IP WiFi DU PC ICI (et seulement ici).                 ║
  // ║  La trouver avec :  ipconfig  → « Carte sans fil Wi-Fi » → IPv4.   ║
  // ║  Cette IP change quand le routeur/PC redémarre : re-vérifier alors.║
  // ╚═══════════════════════════════════════════════════════════════════╝
  /// IP du PC pour un TÉLÉPHONE PHYSIQUE en WiFi (CAS B). Sinon `null`.
  // ignore: unnecessary_nullable_for_final_variable_declarations
  static const String? pcWifiIp = "192.168.100.5";

  /// Sur Android avec [pcWifiIp] = null :
  ///   true  → 127.0.0.1 via `adb reverse` (téléphone USB OU émulateur) — CAS A
  ///   false → 10.0.2.2 (émulateur Android classique) — CAS C
  static const bool useAdbReverse = true;

  /// Port d'écoute du backend Spring Boot.
  static const int port = 8080;

  /// URL de base du backend, calculée selon la cible.
  static String get baseUrl {
    // 1) Web / Desktop : le navigateur tourne sur le PC lui-même.
    if (kIsWeb) return "http://localhost:$port";

    // 2) Téléphone physique en WiFi : on vise l'IP du PC.
    if (pcWifiIp != null) return "http://$pcWifiIp:$port";

    // 3) Android : soit le tunnel adb reverse (127.0.0.1), soit l'émulateur.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return useAdbReverse ? "http://127.0.0.1:$port" : "http://10.0.2.2:$port";
    }

    // 4) Simulateur iOS / Desktop natif : la loopback du PC.
    return "http://127.0.0.1:$port";
  }

  /// Préfixe commun à toutes les ressources REST.
  static const String apiPrefix = "/api";

  /// Délai maximum d'une requête réseau (connexion + réponse).
  /// Volontairement large : le WiFi lent ne doit pas produire de faux
  /// « Serveur injoignable ».
  static const Duration timeout = Duration(seconds: 25);
}
