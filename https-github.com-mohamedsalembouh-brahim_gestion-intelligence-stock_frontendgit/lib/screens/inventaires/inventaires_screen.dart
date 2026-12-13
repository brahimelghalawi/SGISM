import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../models/entrepot.dart';
import '../../models/inventaire.dart';
import '../../providers/auth_provider.dart';
import '../../services/entrepot_service.dart';
import '../../services/inventaire_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/async_view.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';
import 'inventaire_detail_screen.dart';

/// Liste des inventaires + démarrage d'une nouvelle session de comptage.
class InventairesScreen extends StatefulWidget {
  const InventairesScreen({super.key});

  @override
  State<InventairesScreen> createState() => _InventairesScreenState();
}

class _InventairesScreenState extends State<InventairesScreen> {
  late Future<List<Inventaire>> _future;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Inventaire>> _load() =>
      context.read<InventaireService>().getAll();

  Future<void> _refresh() async {
    final f = _load();
    setState(() {
      _future = f;
    });
    await f;
  }

  Future<void> _openDetail(int inventaireId) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => InventaireDetailScreen(inventaireId: inventaireId),
      ),
    );
    if (changed == true) _refresh();
  }

  /// Démarre un inventaire : choix de l'entrepôt -> POST /demarrer -> comptage.
  Future<void> _startInventaire() async {
    if (_starting) return;
    final l = AppLocalizations.of(context);
    final List<Entrepot> entrepots;
    try {
      entrepots = await context.read<EntrepotService>().getAll();
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e);
      return;
    }
    if (!mounted) return;
    if (entrepots.isEmpty) {
      AppSnackbar.error(context, l.noEntrepotMessage);
      return;
    }
    final entrepotId = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _EntrepotPicker(entrepots: entrepots),
    );
    if (entrepotId == null || !mounted) return;

    setState(() => _starting = true);
    try {
      final inventaire =
          await context.read<InventaireService>().demarrer(entrepotId);
      if (!mounted) return;
      setState(() => _starting = false);
      AppSnackbar.success(context, l.inventaireStarted);
      if (inventaire.id != null) {
        await _openDetail(inventaire.id!);
      }
      _refresh();
    } catch (e) {
      if (!mounted) return;
      setState(() => _starting = false);
      AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final canEdit = context.watch<AuthProvider>().permissions.canEditInventaires;
    return Scaffold(
      appBar: AppBar(title: Text(l.navInventaires)),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              heroTag: 'fab_inventaire',
              onPressed: _starting ? null : _startInventaire,
              icon: _starting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.add_rounded),
              label: Text(l.newInventaire),
            )
          : null,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: AsyncView<List<Inventaire>>(
          future: _future,
          onRetry: _refresh,
          isEmpty: (d) => d.isEmpty,
          emptyView: _empty(canEdit),
          builder: (context, list) => ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) => _InventaireCard(
              inventaire: list[i],
              onTap: () => _openDetail(list[i].id!),
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty(bool canEdit) {
    final l = AppLocalizations.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: EmptyState(
            icon: Icons.fact_check_outlined,
            title: l.noInventaire,
            message: l.noInventaireMessage,
            action: canEdit
                ? ElevatedButton.icon(
                    onPressed: _startInventaire,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l.newInventaire),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Badge de statut d'inventaire (couleur + icône).
({Color color, IconData icon, String label}) inventaireStatusStyle(
    AppLocalizations l, StatutInventaire statut) {
  switch (statut) {
    case StatutInventaire.enCours:
      return (
        color: AppColors.warning,
        icon: Icons.timelapse_rounded,
        label: l.statutEnCours,
      );
    case StatutInventaire.cloture:
      return (
        color: AppColors.success,
        icon: Icons.check_circle_rounded,
        label: l.statutCloture,
      );
  }
}

class _InventaireCard extends StatelessWidget {
  final Inventaire inventaire;
  final VoidCallback onTap;
  const _InventaireCard({required this.inventaire, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final s = inventaireStatusStyle(l, inventaire.statut);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.card),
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
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadii.iconBadge),
              ),
              child: const Icon(Icons.fact_check_rounded,
                  color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    inventaire.entrepotNom ??
                        l.entrepotNumber(inventaire.entrepotId ?? '—'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    Formatters.date(inventaire.dateInventaire),
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusBadge(label: s.label, color: s.color, icon: s.icon),
          ],
        ),
      ),
    );
  }
}

/// Sélecteur d'entrepôt pour démarrer un inventaire.
class _EntrepotPicker extends StatelessWidget {
  final List<Entrepot> entrepots;
  const _EntrepotPicker({required this.entrepots});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.logo)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l.selectEntrepotToCount, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: entrepots.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) {
                final e = entrepots[i];
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.button),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  leading: const Icon(Icons.warehouse_rounded,
                      color: AppColors.primary),
                  title: Text(e.nom),
                  subtitle: (e.adresse != null && e.adresse!.isNotEmpty)
                      ? Text(e.adresse!,
                          maxLines: 1, overflow: TextOverflow.ellipsis)
                      : null,
                  trailing: Icon(isRtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded),
                  onTap: () => Navigator.pop(context, e.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
