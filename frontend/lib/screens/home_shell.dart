import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/auth/permissions.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import 'admin/platform_dashboard_screen.dart';
import 'alertes/alertes_screen.dart';
import 'articles/articles_list_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'mouvements/mouvements_screen.dart';
import 'shell_controller.dart';

/// Coquille principale : barre de navigation dont les sections dépendent du rôle.
/// Le Drawer (partagé) donne accès aux sections de configuration et à la gestion.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const Map<AppSection, Widget> _pages = {
    AppSection.platformDashboard: PlatformDashboardScreen(),
    AppSection.dashboard: DashboardScreen(),
    AppSection.articles: ArticlesListScreen(),
    AppSection.mouvements: MouvementsScreen(),
    AppSection.alertes: AlertesScreen(),
  };

  NavigationDestination _destinationFor(AppSection s, AppLocalizations l) {
    switch (s) {
      case AppSection.platformDashboard:
        return NavigationDestination(
          icon: const Icon(Icons.admin_panel_settings_outlined, size: 28),
          selectedIcon: const Icon(Icons.admin_panel_settings_rounded, size: 28),
          label: l.navPlatformDashboardShort,
        );
      case AppSection.dashboard:
        return NavigationDestination(
          icon: const Icon(Icons.dashboard_outlined, size: 28),
          selectedIcon: const Icon(Icons.dashboard_rounded, size: 28),
          label: l.navDashboardShort,
        );
      case AppSection.articles:
        return NavigationDestination(
          icon: const Icon(Icons.inventory_2_outlined, size: 28),
          selectedIcon: const Icon(Icons.inventory_2_rounded, size: 28),
          label: l.navArticles,
        );
      case AppSection.mouvements:
        return NavigationDestination(
          icon: const Icon(Icons.swap_vert_outlined, size: 28),
          selectedIcon: const Icon(Icons.swap_vert_rounded, size: 28),
          label: l.navMouvementsShort,
        );
      case AppSection.alertes:
        return NavigationDestination(
          icon: const Icon(Icons.notifications_outlined, size: 28),
          selectedIcon: const Icon(Icons.notifications_rounded, size: 28),
          label: l.navAlertes,
        );
    }
  }

  List<AppSection> _sectionsFor(Permissions p) {
    return [
      if (p.canViewPlatformDashboard) AppSection.platformDashboard,
      if (p.canViewDashboard) AppSection.dashboard,
      if (p.canViewArticles) AppSection.articles,
      if (p.canViewMouvements) AppSection.mouvements,
      if (p.canViewAlertes) AppSection.alertes,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final l = AppLocalizations.of(context);
    final sections = _sectionsFor(auth.permissions);

    return ChangeNotifierProvider(
      key: ValueKey('ctrl-${sections.length}'),
      create: (_) => ShellController(sections),
      child: Consumer<ShellController>(
        builder: (context, shell, _) {
          return Scaffold(
            body: IndexedStack(
              index: shell.index,
              children: [for (final s in sections) _pages[s]!],
            ),
            // Une seule section (ex : SUPER_ADMIN -> plateforme) : pas de barre
            // de navigation, la navigation se fait via le Drawer.
            bottomNavigationBar: sections.length <= 1
                ? null
                : NavigationBar(
                    selectedIndex: shell.index,
                    onDestinationSelected: shell.setIndex,
                    destinations: [
                      for (final s in sections) _destinationFor(s, l)
                    ],
                  ),
          );
        },
      ),
    );
  }
}
