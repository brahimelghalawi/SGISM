import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_shapes.dart';

/// AppBar « héro » des tableaux de bord : bannière d'accueil au dégradé vert
/// sauge (primary → primaryDark), texte et icônes blancs, coins inférieurs
/// arrondis. Le bouton du Drawer (leading) et le sens RTL sont gérés
/// automatiquement par [AppBar].
///
/// Les autres écrans conservent l'AppBar blanche par défaut (cf. AppTheme).
class HeroAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const HeroAppBar({super.key, required this.title, this.actions});

  static const double _height = 64;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: actions,
      toolbarHeight: _height,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      // Icônes de la barre système (heure, batterie) en clair sur le vert.
      systemOverlayStyle: SystemUiOverlayStyle.light,
      iconTheme: const IconThemeData(color: Colors.white),
      actionsIconTheme: const IconThemeData(color: Colors.white),
      titleTextStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.hero),
        ),
      ),
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(AppRadii.hero),
          ),
        ),
      ),
    );
  }
}
