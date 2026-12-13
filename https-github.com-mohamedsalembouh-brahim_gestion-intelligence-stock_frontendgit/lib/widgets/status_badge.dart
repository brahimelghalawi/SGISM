import 'package:flutter/material.dart';

import '../core/theme/app_shapes.dart';

/// Petit badge coloré réutilisable (statut, type, alerte de seuil...).
///
/// Le fond reprend [color] en teinte légère ; le texte et l'icône utilisent une
/// version **assombrie** de [color] pour garantir le contraste sur le fond clair
/// (essentiel pour le warning orange, le succès, etc.).
///
/// Usages sémantiques au point d'appel : actif/inactif (success/gris),
/// lu/non-lu (gris/accent), écart d'inventaire (success/warning/error),
/// statut d'entreprise, statut d'inventaire (EN_COURS/CLOTURE)…
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = _readableForeground(color);
    final labelStyle = Theme.of(context).textTheme.labelSmall;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(AppRadii.badge),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: labelStyle?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }

  /// Renvoie une variante suffisamment foncée de [base] pour rester lisible
  /// sur le fond teinté clair du badge (≈ 13 % de la couleur).
  static Color _readableForeground(Color base) {
    final hsl = HSLColor.fromColor(base);
    return hsl.withLightness((hsl.lightness * 0.78).clamp(0.0, 0.42)).toColor();
  }
}
