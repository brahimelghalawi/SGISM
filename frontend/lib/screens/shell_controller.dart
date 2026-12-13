import 'package:flutter/foundation.dart';

/// Sections principales accessibles via la barre de navigation / le drawer.
/// [platformDashboard] est réservée au SUPER_ADMIN (administrateur plateforme).
enum AppSection { platformDashboard, dashboard, articles, mouvements, alertes }

/// Contrôleur d'état de la coquille principale.
///
/// La liste [sections] est calculée selon le rôle (cf. HomeShell), si bien que
/// l'onglet courant est un index dans CETTE liste filtrée, pas un index fixe.
class ShellController extends ChangeNotifier {
  final List<AppSection> sections;
  ShellController(this.sections);

  int _index = 0;
  int get index => _index;

  AppSection get current => sections[_index];

  void setIndex(int value) {
    if (value == _index || value < 0 || value >= sections.length) return;
    _index = value;
    notifyListeners();
  }

  /// Sélectionne une section par son identifiant logique (no-op si masquée).
  void goTo(AppSection section) {
    final i = sections.indexOf(section);
    if (i >= 0) setIndex(i);
  }

  /// Compteur de demandes de focus sur une barre de recherche, et section ciblée.
  /// L'écran de la section [searchTarget] observe ces valeurs : à chaque incrément,
  /// il focalise sa barre de recherche (cf. bouton loupe des tableaux de bord).
  int _searchRequest = 0;
  int get searchRequest => _searchRequest;

  AppSection? _searchTarget;
  AppSection? get searchTarget => _searchTarget;

  /// Ouvre la section [section] (si accessible pour ce rôle) et demande le focus
  /// de sa barre de recherche. Permet de cibler la recherche selon le contexte
  /// du rôle (articles, mouvements, alertes…). No-op si la section est masquée.
  void openSearch(AppSection section) {
    if (!sections.contains(section)) return;
    goTo(section);
    _searchTarget = section;
    _searchRequest++;
    notifyListeners();
  }
}
