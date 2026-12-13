import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/permissions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../models/alerte.dart';
import '../../providers/auth_provider.dart';
import '../../services/dashboard_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/async_view.dart';
import '../../widgets/hero_app_bar.dart';
import '../../widgets/indicator_card.dart';
import '../../widgets/section_title.dart';
import '../../widgets/shortcut_tile.dart';
import '../categories/categories_screen.dart';
import '../entrepots/entrepots_screen.dart';
import '../shell_controller.dart';
import '../tab_refresh_mixin.dart';

/// Tableau de bord : indicateurs clés + raccourcis + dernières alertes.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TabRefreshMixin {
  late Future<DashboardData> _future;

  @override
  AppSection get tabSection => AppSection.dashboard;

  @override
  Future<void> refreshOnReturn() => _refresh();

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<DashboardData> _load() =>
      context.read<DashboardService>().load();

  Future<void> _refresh() async {
    final f = _load();
    setState(() {
      _future = f;
    });
    await f;
  }

  /// Ouvre la recherche dans la section la plus pertinente pour le rôle :
  /// articles si accessibles, sinon mouvements, sinon alertes (cas du décideur).
  void _openContextSearch(BuildContext context, Permissions p) {
    final shell = context.read<ShellController>();
    if (p.canViewArticles) {
      shell.openSearch(AppSection.articles);
    } else if (p.canViewMouvements) {
      shell.openSearch(AppSection.mouvements);
    } else {
      shell.openSearch(AppSection.alertes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Titre = nom de l'entreprise de l'utilisateur connecté (ex : "brahimGo"),
    // avec repli sur le libellé générique si indisponible.
    final entrepriseNom = context.watch<AuthProvider>().user?.entrepriseNom;
    final title = (entrepriseNom != null && entrepriseNom.trim().isNotEmpty)
        ? entrepriseNom.trim()
        : l.navDashboard;
    final p = context.watch<AuthProvider>().permissions;
    return Scaffold(
      drawer: const AppDrawer(),
      // Pas de bouton de rafraîchissement manuel : les données se rechargent
      // automatiquement au retour sur l'onglet (TabRefreshMixin) et après les
      // mutations ; le pull-to-refresh reste disponible.
      appBar: HeroAppBar(
        title: title,
        actions: [
          // Bouton recherche visible pour TOUS les rôles métier : il cible le
          // contexte le plus pertinent du rôle (articles, sinon mouvements,
          // sinon alertes pour le décideur).
          IconButton(
            tooltip: l.search,
            icon: const Icon(Icons.search_rounded),
            onPressed: () => _openContextSearch(context, p),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: AsyncView<DashboardData>(
          future: _future,
          onRetry: _refresh,
          builder: (context, data) => _content(context, data),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, DashboardData data) {
    final l = AppLocalizations.of(context);
    final p = context.watch<AuthProvider>().permissions;
    final shortcuts = <Widget>[
      if (p.canEditArticles)
        ShortcutTile(
          icon: Icons.add_box_rounded,
          color: AppColors.primary,
          title: l.shortcutNewArticle,
          subtitle: l.shortcutNewArticleSub,
          onTap: () => context.read<ShellController>().goTo(AppSection.articles),
        ),
      if (p.canEditMouvements)
        ShortcutTile(
          icon: Icons.swap_vert_rounded,
          color: AppColors.accent,
          title: l.shortcutNewMouvement,
          subtitle: l.shortcutNewMouvementSub,
          onTap: () =>
              context.read<ShellController>().goTo(AppSection.mouvements),
        ),
      if (p.canViewCategories)
        ShortcutTile(
          icon: Icons.category_rounded,
          color: AppColors.info,
          title: l.shortcutCategories,
          subtitle: l.shortcutCategoriesSub,
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CategoriesScreen()),
            );
            // Retour de la gestion des catégories : indicateurs à jour.
            if (mounted) await _refresh();
          },
        ),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxxl),
      children: [
        SectionTitle(l.overview),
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
              label: l.indicatorArticles,
              value: '${data.nombreArticles}',
              icon: Icons.inventory_2_rounded,
              color: AppColors.primary,
              onTap: p.canViewArticles
                  ? () =>
                      context.read<ShellController>().goTo(AppSection.articles)
                  : null,
            ),
            IndicatorCard(
              label: l.indicatorAlertsActive,
              value: '${data.alertesNonLues}',
              icon: Icons.notifications_active_rounded,
              color: AppColors.accent,
              onTap: p.canViewAlertes
                  ? () =>
                      context.read<ShellController>().goTo(AppSection.alertes)
                  : null,
            ),
            IndicatorCard(
              label: l.indicatorEntrepots,
              value: '${data.nombreEntrepots}',
              icon: Icons.warehouse_rounded,
              color: AppColors.info,
              onTap: p.canViewEntrepots
                  ? () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const EntrepotsScreen()),
                      );
                      // Retour de la gestion des entrepôts : compteur à jour.
                      if (mounted) await _refresh();
                    }
                  : null,
            ),
            IndicatorCard(
              label: l.indicatorEstimatedValue,
              value: Formatters.compactCurrency(data.valeurStock),
              icon: Icons.payments_rounded,
              color: AppColors.success,
            ),
          ],
        ),
        if (shortcuts.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxl),
          SectionTitle(l.shortcuts),
          const SizedBox(height: AppSpacing.md),
          ...shortcuts,
        ],
        const SizedBox(height: AppSpacing.xxl),
        SectionTitle(l.latestAlerts),
        const SizedBox(height: AppSpacing.md),
        if (data.dernieresAlertes.isEmpty)
          _EmptyHint(
            icon: Icons.check_circle_rounded,
            text: l.noAlertsHint,
          )
        else
          ...data.dernieresAlertes.map((a) => _AlerteMini(alerte: a)),
      ],
    );
  }
}

class _AlerteMini extends StatelessWidget {
  final Alerte alerte;
  const _AlerteMini({required this.alerte});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final unread = alerte.statut == StatutAlerte.nonLue;
    final accentColor = unread ? AppColors.accent : AppColors.textSecondary;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.level1,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadii.iconBadge),
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: accentColor,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alerte.articleDesignation ??
                        alerte.type ??
                        l.alertFallbackTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    alerte.message ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              Formatters.date(alerte.dateCreation),
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyHint({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.success, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
