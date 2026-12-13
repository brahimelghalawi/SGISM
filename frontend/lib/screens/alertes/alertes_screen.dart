import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/alerte.dart';
import '../../services/alerte_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/async_view.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';
import '../shell_controller.dart';
import '../tab_refresh_mixin.dart';

/// Écran Alertes : articles en alerte de seuil / rupture.
class AlertesScreen extends StatefulWidget {
  const AlertesScreen({super.key});

  @override
  State<AlertesScreen> createState() => _AlertesScreenState();
}

class _AlertesScreenState extends State<AlertesScreen> with TabRefreshMixin {
  late Future<List<Alerte>> _future;
  String _query = '';

  /// Id de l'alerte en cours de marquage (pour l'état de chargement par carte).
  int? _busyId;

  /// Focus de la barre de recherche, activé à la demande depuis le dashboard
  /// (bouton loupe) via [ShellController.searchRequest] ciblant cette section.
  final FocusNode _searchFocus = FocusNode();
  int _lastSearchRequest = 0;

  @override
  AppSection get tabSection => AppSection.alertes;

  @override
  Future<void> refreshOnReturn() => _refresh();

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  Future<List<Alerte>> _load() => context.read<AlerteService>().getAll();

  /// Filtrage client : nom d'article, type, message et statut (libellé localisé).
  List<Alerte> _filter(List<Alerte> list, AppLocalizations l) {
    if (_query.trim().isEmpty) return list;
    final q = _query.toLowerCase();
    return list.where((a) {
      final fields = <String?>[
        a.articleDesignation,
        a.type,
        a.message,
        statutAlerteLabel(l, a.statut),
      ];
      return fields.any((f) => f != null && f.toLowerCase().contains(q));
    }).toList();
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() {
      _future = f;
    });
    await f;
  }

  Future<void> _markAsRead(Alerte a) async {
    if (a.id == null) return;
    setState(() => _busyId = a.id);
    try {
      await context.read<AlerteService>().marquerCommeLue(a.id!);
      if (!mounted) return;
      AppSnackbar.success(
          context, AppLocalizations.of(context).alerteMarkedAsRead);
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _delete(Alerte a) async {
    try {
      await context.read<AlerteService>().delete(a.id!);
      if (!mounted) return;
      AppSnackbar.success(context, AppLocalizations.of(context).alerteDeleted);
      _refresh();
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Demande de focus venue du dashboard (bouton loupe) ciblant cette section.
    final shell = context.watch<ShellController>();
    if (shell.searchTarget == AppSection.alertes &&
        shell.searchRequest != _lastSearchRequest) {
      _lastSearchRequest = shell.searchRequest;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocus.requestFocus();
      });
    }
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: Text(l.navAlertes)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: TextField(
              focusNode: _searchFocus,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l.searchAlerteHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _refresh,
              child: AsyncView<List<Alerte>>(
                future: _future,
                onRetry: _refresh,
                isEmpty: (d) => d.isEmpty,
                emptyView: _empty(),
                builder: (context, list) {
                  final filtered = _filter(list, l);
                  if (filtered.isEmpty) {
                    return EmptyState(
                      icon: Icons.search_off_rounded,
                      title: l.noResults,
                      message: l.noResultsGeneric,
                    );
                  }
                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg,
                        AppSpacing.xs, AppSpacing.lg, AppSpacing.xxl),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) => _AlerteCard(
                      alerte: filtered[i],
                      busy: _busyId == filtered[i].id,
                      onMarkAsRead: () => _markAsRead(filtered[i]),
                      onDelete: () => _delete(filtered[i]),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() {
    final l = AppLocalizations.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: EmptyState(
            icon: Icons.verified_rounded,
            title: l.noAlerte,
            message: l.noAlerteMessage,
          ),
        ),
      ],
    );
  }
}

class _AlerteCard extends StatelessWidget {
  final Alerte alerte;
  final bool busy;
  final VoidCallback onMarkAsRead;
  final VoidCallback onDelete;

  const _AlerteCard({
    required this.alerte,
    required this.busy,
    required this.onMarkAsRead,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final unread = alerte.statut == StatutAlerte.nonLue;
    final color = unread ? AppColors.accent : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(
          color: unread
              ? AppColors.accent.withValues(alpha: 0.4)
              : AppColors.border,
        ),
        boxShadow: AppShadows.level1,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadii.iconBadge),
            ),
            child: Icon(Icons.warning_amber_rounded, color: color, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        alerte.articleDesignation ??
                            alerte.type ??
                            l.alertFallbackTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge(
                      label: statutAlerteLabel(l, alerte.statut),
                      color: unread ? AppColors.accent : AppColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  alerte.message ?? '—',
                  style: textTheme.bodySmall?.copyWith(height: 1.3),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      Formatters.dateTime(alerte.dateCreation),
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Action "marquer comme lu" : uniquement pour les alertes NON_LUE.
              if (unread)
                IconButton(
                  tooltip: l.markAsRead,
                  onPressed: busy ? null : onMarkAsRead,
                  icon: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.accent),
                        )
                      : const Icon(Icons.check_circle_outline_rounded,
                          size: 24, color: AppColors.accent),
                ),
              IconButton(
                tooltip: l.delete,
                onPressed: onDelete,
                icon: const Icon(Icons.close_rounded,
                    size: 20, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
