import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/utils/formatters.dart';

/// Gère la langue de l'application (fr / ar / en) et la persiste.
///
/// Le français est la langue par défaut. Le choix est restauré au démarrage
/// depuis le stockage sécurisé (cohérent avec [AuthProvider]).
class LocaleProvider extends ChangeNotifier {
  static const _kLocale = 'app_locale';

  /// Locales supportées par l'application (ordre d'affichage du sélecteur).
  static const List<Locale> supportedLocales = [
    Locale('fr'),
    Locale('ar'),
    Locale('en'),
  ];

  /// Locale Material/intl associée à chaque langue (formatage dates/nombres).
  static const Map<String, String> _intlLocale = {
    'fr': 'fr_FR',
    'ar': 'ar',
    'en': 'en_US',
  };

  final FlutterSecureStorage _storage;
  Locale _locale = const Locale('fr');

  LocaleProvider({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Locale get locale => _locale;

  /// Restaure la langue sauvegardée ; français par défaut si aucune.
  Future<void> load() async {
    try {
      final code = await _storage.read(key: _kLocale);
      if (code != null &&
          supportedLocales.any((l) => l.languageCode == code)) {
        _locale = Locale(code);
      }
    } catch (_) {
      // Stockage indisponible -> on garde le français par défaut.
    }
    Formatters.setLocale(_intlLocale[_locale.languageCode] ?? 'fr_FR');
    notifyListeners();
  }

  /// Applique immédiatement une nouvelle langue et la persiste.
  Future<void> setLocale(Locale locale) async {
    if (_locale.languageCode == locale.languageCode) return;
    _locale = Locale(locale.languageCode);
    Formatters.setLocale(_intlLocale[_locale.languageCode] ?? 'fr_FR');
    notifyListeners();
    try {
      await _storage.write(key: _kLocale, value: _locale.languageCode);
    } catch (_) {
      // Échec d'écriture : non bloquant, la langue reste appliquée en mémoire.
    }
  }
}
