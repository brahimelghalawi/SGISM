import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/route_observer.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../l10n/app_localizations.dart';
import '../../models/admin_stats.dart';
import '../../services/admin_stats_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/async_view.dart';
import '../../widgets/hero_app_bar.dart';
import '../../widgets/indicator_card.dart';
import '../../widgets/section_title.dart';
import '../../widgets/shortcut_tile.dart';
import '../shell_controller.dart';
import '../tab_refresh_mixin.dart';
import 'entreprises_screen.dart';
import 'users_screen.dart';

/// Tableau de bord de la PLATEFORME (SUPER_ADMIN).
///
/// N'affiche que des statistiques globales agrégées (nombre d'entreprises,
/// d'entreprises actives, d'utilisateurs) issues de GET /api/admin/stats, plus
/// des raccourcis vers la gestion des entreprises et des utilisateurs.
/// Aucune donnée métier d'une entreprise n'est exposée ici.
class PlatformDashboardScreen extends StatefulWidget {
  const PlatformDashboardScreen({super.key});

  @override
  State<PlatformDashboardScreen> createState() =>
      _PlatformDashboardScreenState();
}

class _PlatformDashboardScreenState extends State<PlatformDashboardScreen>
    with TabRefreshMixin, RouteAware {
  late Future<AdminStats> _future;

  @override
  AppSection get tabSection => AppSection.platformDashboard;

  @override
  Future<void> refreshOnReturn() => _refresh();

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // S'abonne à l'observateur de routes : couvre le retour d'un écran de gestion
    // ouvert depuis le DRAWER (push sur le root navigator), que le TabRefreshMixin
    // (changement d'onglet) ne détecte pas. Garantit que le compteur
    // « entreprises actives » reflète IMMÉDIATEMENT toute (dés)activation.
    final route = ModalRoute.of(context);
    if (route is ModalRoute<void>) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  /// Retour sur le tableau de bord après dépilement d'une route empilée
  /// (entreprises / utilisateurs / profil) : on recharge les statistiques.
  @override
  void didPopNext() => _refresh();

  Future<AdminStats> _load() =>
      context.read<AdminStatsService>().getStats();

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      drawer: const AppDrawer(),
      // Rafraîchissement automatique (retour d'onglet + retour des écrans de
      // gestion) : plus de bouton manuel. Le pull-to-refresh reste disponible.
      appBar: HeroAppBar(
        title: l.navPlatformDashboard,
        actions: [
          // Recherche du SUPER_ADMIN : cible les entreprises (et la gestion des
          // utilisateurs via l'écran dédié), pas les données métier.
          IconButton(
            tooltip: l.search,
            icon: const Icon(Icons.search_rounded),
            onPressed: () =>
                _push(context, const EntreprisesScreen(autofocusSearch: true)),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: AsyncView<AdminStats>(
          future: _future,
          onRetry: _refresh,
          builder: (context, data) => _content(context, data),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, AdminStats data) {
    final l = AppLocalizations.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxxl),
      children: [
        SectionTitle(l.platformOverview),
        const SizedBox(height: AppSpacing.md),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.05,
          children: [
            IndicatorCard(
              label: l.indicatorEntreprises,
              value: '${data.nbEntreprises}',
              icon: Icons.business_rounded,
              color: AppColors.primary,
              onTap: () => _push(context, const EntreprisesScreen()),
            ),
            IndicatorCard(
              label: l.indicatorEntreprisesActives,
              value: '${data.nbEntreprisesActives}',
              icon: Icons.verified_rounded,
              color: AppColors.success,
            ),
            IndicatorCard(
              label: l.indicatorUtilisateurs,
              value: '${data.nbUtilisateurs}',
              icon: Icons.group_rounded,
              color: AppColors.info,
              onTap: () => _push(context, const UsersScreen()),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxl),
        SectionTitle(l.platformManagement),
        const SizedBox(height: AppSpacing.md),
        ShortcutTile(
          icon: Icons.add_business_rounded,
          color: AppColors.primary,
          title: l.shortcutManageEntreprises,
          subtitle: l.shortcutManageEntreprisesSub,
          onTap: () => _push(context, const EntreprisesScreen()),
        ),
        ShortcutTile(
          icon: Icons.manage_accounts_rounded,
          color: AppColors.accent,
          title: l.shortcutManageUsers,
          subtitle: l.shortcutManageUsersSub,
          onTap: () => _push(context, const UsersScreen()),
        ),
      ],
    );
  }

  Future<void> _push(BuildContext context, Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    // Retour de la gestion (entreprises / utilisateurs) : statistiques à jour.
    if (mounted) await _refresh();
  }
}
