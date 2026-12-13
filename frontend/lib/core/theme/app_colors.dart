import 'package:flutter/material.dart';

/// Palette de l'application — Design System « Sauge & Sable ».
///
/// Source de vérité unique des couleurs. Les écrans/widgets ne doivent référencer
/// que ces tokens (jamais de `Color(0x...)` en dur).
///
/// Vert sauge calme pour la marque + ambre doux pour les mises en avant, sur des
/// neutres chauds. Chaque sémantique dispose d'une variante « soft » (fond clair
/// pour pastilles/badges).
///
/// Note de compatibilité : certains tokens historiques (`textPrimary`, `danger`)
/// sont conservés comme **alias** des noms canoniques (`textTitle`, `error`) pour
/// ne pas casser les écrans existants.
class AppColors {
  AppColors._();

  // ── Primaire / marque ──────────────────────────────────────────────────
  /// Vert sauge profond — couleur primaire de la marque.
  static const Color primary = Color(0xFF3B7A57);
  static const Color primaryDark = Color(0xFF2C5C42);
  static const Color primaryLight = Color(0xFF6BA585);

  /// Fond vert très clair — pastilles, sélection, surfaces primaires douces.
  static const Color primarySoft = Color(0xFFE7F0EB);

  /// Accent ambre doux — FAB, CTA, mise en avant.
  static const Color accent = Color(0xFFE8A04D);
  static const Color accentDark = Color(0xFFC9822F);
  static const Color accentSoft = Color(0xFFFBEEDC);

  // ── Neutres (chauds, doux) ───────────────────────────────────────────────
  /// Fond général de l'application (blanc cassé chaud).
  static const Color background = Color(0xFFF6F7F5);

  /// Surface des cartes / feuilles.
  static const Color surface = Color(0xFFFFFFFF);

  /// Surface secondaire (champs, fonds discrets, états vides).
  static const Color surfaceMuted = Color(0xFFF0F2EF);

  /// Bordures fines.
  static const Color border = Color(0xFFE4E8E3);

  // ── Texte ──────────────────────────────────────────────────────────────
  /// Texte de titre (presque noir verdâtre).
  static const Color textTitle = Color(0xFF1E2A23);

  /// Texte de corps.
  static const Color textBody = Color(0xFF41504A);

  /// Texte secondaire (légendes, sous-titres, dates).
  static const Color textSecondary = Color(0xFF7A877F);

  /// Texte tertiaire / hint / placeholder.
  static const Color textTertiary = Color(0xFFA4AFA8);

  /// Texte/icône posé sur la couleur primaire.
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Sémantiques (+ variantes « soft » pour fonds de pastilles/badges) ─────
  static const Color success = Color(0xFF3B9E6B);
  static const Color successSoft = Color(0xFFE3F3EA);

  static const Color warning = Color(0xFFD98A2B);
  static const Color warningSoft = Color(0xFFFBEEDC);

  /// Erreur / action destructive.
  static const Color error = Color(0xFFD0584E);
  static const Color errorSoft = Color(0xFFFBE7E4);

  static const Color info = Color(0xFF4A7FB5);
  static const Color infoSoft = Color(0xFFE6EFF7);

  /// Couleur d'appoint (ex : transferts) — violet doux.
  static const Color violet = Color(0xFF7E6BC4);
  static const Color violetSoft = Color(0xFFEDE9F7);

  // ── Alias de compatibilité ────────────────────────────────────────────────
  /// Ancien nom de [textTitle].
  static const Color textPrimary = textTitle;

  /// Ancien nom de [error].
  static const Color danger = error;
}
