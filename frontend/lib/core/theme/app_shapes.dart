import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Rayons d'arrondi du Design System (échelle unique).
///
/// À utiliser partout via `BorderRadius.circular(AppRadii.card)` plutôt que des
/// valeurs en dur.
class AppRadii {
  AppRadii._();

  /// Cartes / conteneurs principaux.
  static const double card = 16;

  /// Boutons et champs de formulaire.
  static const double button = 12;

  /// Pastilles d'icône (KPI, raccourcis).
  static const double iconBadge = 14;

  /// Badges / chips / pastilles de statut.
  static const double badge = 8;

  /// Logo / wordmark (splash, login).
  static const double logo = 24;

  /// Coins inférieurs de la bannière « héro » du dashboard.
  static const double hero = 24;
}

/// Espacement de base (rythme 4 pt) — référence pour les phases suivantes.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Ombres douces réutilisables du Design System.
///
/// - [level1] : cartes / KPI — ombre légèrement teintée par la primaire (rendu
///   premium, plus présent que du noir très transparent).
/// - [level2] : éléments flottants (FAB, bottom sheets, menus).
class AppShadows {
  AppShadows._();

  /// Ombre niveau 1 — cartes et indicateurs.
  static const List<BoxShadow> level1 = [
    BoxShadow(
      color: Color(0x123B7A57), // primary (sauge) @ ~7 %
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  /// Ombre niveau 2 — éléments flottants.
  static const List<BoxShadow> level2 = [
    BoxShadow(
      color: Color(0x1F000000), // noir @ ~12 %
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  /// Garde une référence explicite à [AppColors.primary] pour documenter la
  /// provenance de la teinte de [level1] (la constante hex ci-dessus en dérive).
  static const Color level1Tint = AppColors.primary;
}
