import 'package:intl/intl.dart';

/// Fonctions de formatage (montants, dates) selon la locale active.
///
/// La locale est pilotée par [LocaleProvider] via [Formatters.setLocale] ;
/// par défaut le français (fr_FR). Les dates/nombres s'adaptent à la langue
/// (l'arabe affiche par ex. les chiffres et l'ordre adéquats).
class Formatters {
  Formatters._();

  static String _locale = 'fr_FR';

  /// Définit la locale utilisée pour le formatage des dates et nombres.
  static void setLocale(String locale) {
    _locale = locale;
    Intl.defaultLocale = locale;
  }

  static String currency(num value) => NumberFormat.currency(
        locale: _locale,
        symbol: 'MRU',
        decimalDigits: 2,
      ).format(value);

  static String compactCurrency(num value) =>
      NumberFormat.compactCurrency(locale: _locale, symbol: 'MRU')
          .format(value);

  /// Nombre localisé (séparateurs + chiffres selon la langue, ex. arabe).
  /// Les entiers s'affichent sans décimale ; sinon jusqu'à [maxDecimals].
  static String number(num value, {int maxDecimals = 1}) {
    final f = NumberFormat.decimalPattern(_locale);
    f.maximumFractionDigits =
        value == value.roundToDouble() ? 0 : maxDecimals;
    return f.format(value);
  }

  static String date(DateTime? value) =>
      value == null ? '—' : DateFormat.yMd(_locale).format(value);

  /// Libellé court jour/mois (axe du graphique de prévision).
  static String dayMonth(DateTime value) => DateFormat.Md(_locale).format(value);

  static String dateTime(DateTime? value) => value == null
      ? '—'
      : '${DateFormat.yMd(_locale).format(value)} '
          '${DateFormat.Hm(_locale).format(value)}';
}
