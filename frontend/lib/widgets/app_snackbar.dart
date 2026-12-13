import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/l10n_helpers.dart';
import '../l10n/app_localizations.dart';

/// Helpers pour afficher des snackbars cohérentes (succès / erreur).
class AppSnackbar {
  AppSnackbar._();

  static void success(BuildContext context, String message) {
    _show(context, message, AppColors.success, Icons.check_circle_rounded);
  }

  /// Affiche une erreur. Si [error] est déjà une chaîne (message de
  /// validation localisé), elle est affichée telle quelle ; sinon le message
  /// est dérivé de l'exception via [localizedError].
  static void error(BuildContext context, Object error) {
    final message = error is String
        ? error
        : localizedError(AppLocalizations.of(context), error);
    _show(context, message, AppColors.danger, Icons.error_rounded);
  }

  static void info(BuildContext context, String message) {
    _show(context, message, AppColors.info, Icons.info_rounded);
  }

  static void _show(
      BuildContext context, String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: color,
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
