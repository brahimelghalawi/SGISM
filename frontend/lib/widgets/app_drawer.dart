import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_shapes.dart';
import '../core/utils/l10n_helpers.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../screens/admin/entreprises_screen.dart';
import '../screens/admin/users_screen.dart';
import '../screens/categories/categories_screen.dart';
import '../screens/entrepots/entrepots_screen.dart';
import '../screens/inventaires/inventaires_screen.dart';
import '../screens/previsions/previsions_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/rapports/rapports_screen.dart';
import '../screens/shell_controller.dart';

/// Drawer latéral partagé : entête utilisateur, navigation filtrée par rôle,
/// sélecteur d'entreprise (SUPER_ADMIN) et déconnexion.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _goSection(BuildContext context, AppSection section) {
    Navigator.pop(context);
    context.read<ShellController>().goTo(section);
  }

  void _push(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.of(context, rootNavigator: true)
        .push(MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _logout(BuildContext context) async {
    Navigator.pop(context);
    await context.read<AuthProvider>().logout();
  }

  /// Ouvre « Mon profil » : tout utilisateur peut éditer ses propres infos.
  void _openProfile(BuildContext context) {
    Navigator.pop(context);
    Navigator.of(context, rootNavigator: true)
        .push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final l = AppLocalizations.of(context);
    final p = auth.permissions;
    final user = auth.user;
    final current = context.watch<ShellController>().current;

    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(
                context,
                user?.nomComplet ?? l.defaultUser,
                user == null ? '' : roleLabel(l, user.role),
                _entrepriseLabel(auth, l),
                () => _openProfile(context)),
            const SizedBox(height: AppSpacing.xs),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  if (p.canViewPlatformDashboard)
                    _tile(context, Icons.admin_panel_settings_rounded,
                        l.navPlatformDashboard,
                        selected: current == AppSection.platformDashboard,
                        onTap: () =>
                            _goSection(context, AppSection.platformDashboard)),
                  if (p.canViewDashboard)
                    _tile(context, Icons.dashboard_rounded, l.navDashboard,
                        selected: current == AppSection.dashboard,
                        onTap: () => _goSection(context, AppSection.dashboard)),
                  if (p.canViewArticles)
                    _tile(context, Icons.inventory_2_rounded, l.navArticles,
                        selected: current == AppSection.articles,
                        onTap: () => _goSection(context, AppSection.articles)),
                  if (p.canViewMouvements)
                    _tile(context, Icons.swap_vert_rounded,
                        l.navMouvements,
                        selected: current == AppSection.mouvements,
                        onTap: () =>
                            _goSection(context, AppSection.mouvements)),
                  if (p.canViewAlertes)
                    _tile(context, Icons.notifications_rounded, l.navAlertes,
                        selected: current == AppSection.alertes,
                        onTap: () => _goSection(context, AppSection.alertes)),
                  if (p.canViewInventaires)
                    _tile(context, Icons.fact_check_rounded, l.navInventaires,
                        onTap: () =>
                            _push(context, const InventairesScreen())),
                  if (p.canViewPrevisions)
                    _tile(context, Icons.insights_rounded, l.navPrevisions,
                        onTap: () =>
                            _push(context, const PrevisionsScreen())),
                  if (p.canViewRapports)
                    _tile(context, Icons.bar_chart_rounded, l.navRapports,
                        onTap: () =>
                            _push(context, const RapportsScreen())),
                  if (p.canViewEntrepots || p.canViewCategories)
                    _sectionLabel(l.sectionConfiguration),
                  if (p.canViewEntrepots)
                    _tile(context, Icons.warehouse_rounded, l.navEntrepots,
                        onTap: () =>
                            _push(context, const EntrepotsScreen())),
                  if (p.canViewCategories)
                    _tile(context, Icons.category_rounded, l.navCategories,
                        onTap: () =>
                            _push(context, const CategoriesScreen())),
                  if (p.canManageUsers || p.canManageEntreprises)
                    _sectionLabel(l.sectionAdministration),
                  if (p.canManageUsers)
                    _tile(context, Icons.group_rounded, l.navUtilisateurs,
                        onTap: () => _push(context, const UsersScreen())),
                  if (p.canManageEntreprises)
                    _tile(context, Icons.business_rounded, l.navEntreprises,
                        onTap: () =>
                            _push(context, const EntreprisesScreen())),
                ],
              ),
            ),
            const Divider(),
            _tile(context, Icons.translate_rounded, l.language,
                onTap: () => _showLanguagePicker(context, l)),
            _tile(context, Icons.logout_rounded, l.drawerLogout,
                color: AppColors.error, onTap: () => _logout(context)),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.md),
              child: Text(
                l.appVersion,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showLanguagePicker(
      BuildContext context, AppLocalizations l) async {
    final localeProvider = context.read<LocaleProvider>();
    final current = localeProvider.locale.languageCode;
    // Noms de langues affichés dans leur propre langue (autonymes).
    const names = {'ar': 'العربية', 'fr': 'Français', 'en': 'English'};
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l.selectLanguage),
        children: [
          for (final code in const ['ar', 'fr', 'en'])
            ListTile(
              title: Text(names[code]!),
              trailing: code == current
                  ? const Icon(Icons.check_rounded, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.pop(ctx, code),
            ),
        ],
      ),
    );
    if (selected != null) {
      await localeProvider.setLocale(Locale(selected));
      if (context.mounted) Navigator.pop(context);
    }
  }

  String _entrepriseLabel(AuthProvider auth, AppLocalizations l) {
    final user = auth.user;
    if (user == null) return '';
    // Le SUPER_ADMIN est l'administrateur de la plateforme, pas d'une entreprise.
    if (auth.permissions.isSuperAdmin) {
      return l.platformScope;
    }
    return user.entrepriseNom ?? l.entrepriseNumber(user.entrepriseId ?? '—');
  }

  Widget _header(BuildContext context, String nom, String role,
      String entreprise, VoidCallback onEdit) {
    final textTheme = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    // L'en-tête n'est plus cliquable : pour éviter toute édition accidentelle,
    // l'édition du profil passe EXCLUSIVEMENT par le bouton crayon ci-dessous.
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xl, AppSpacing.xxl, AppSpacing.xl, AppSpacing.xl),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white,
                child: Text(
                  _initials(nom),
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _roleChip(context, role),
                  ],
                ),
              ),
              // Seul point d'entrée vers l'édition du profil : le crayon.
              IconButton(
                onPressed: onEdit,
                tooltip: l.editMyProfile,
                icon: const Icon(Icons.edit_rounded),
                color: Colors.white,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(Icons.business_rounded,
                  size: 18, color: Colors.white.withValues(alpha: 0.85)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  entreprise,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roleChip(BuildContext context, String role) {
    if (role.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadii.badge),
      ),
      child: Text(
        role,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: Colors.white),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Widget _sectionLabel(String text) {
    return Builder(
      builder: (context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.sm),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
                letterSpacing: 1,
              ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label,
      {bool selected = false, Color? color, required VoidCallback onTap}) {
    final fg = color ??
        (selected ? AppColors.primary : AppColors.textSecondary);
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: fg),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color ??
                  (selected ? AppColors.primary : AppColors.textTitle),
            ),
      ),
      selected: selected,
      selectedTileColor: AppColors.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button)),
      contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg),
    );
  }
}
