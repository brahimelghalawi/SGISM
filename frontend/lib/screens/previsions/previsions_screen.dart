import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/prevision.dart';
import '../../services/prevision_service.dart';
import '../../widgets/async_view.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';
import 'prevision_detail_screen.dart';

/// Couleur sémantique associée à un niveau de risque affiché.
Color riskColor(RisqueAffiche r) {
  switch (r) {
    case RisqueAffiche.rupture:
    case RisqueAffiche.imminente:
      return AppColors.error;
    case RisqueAffiche.aSurveiller:
      return AppColors.warning;
    case RisqueAffiche.ok:
      return AppColors.success;
    case RisqueAffiche.insuffisant:
      return AppColors.textSecondary;
  }
}

/// Écran « Prévisions » : liste des articles triés par risque de rupture.
class PrevisionsScreen extends StatefulWidget {
  const PrevisionsScreen({super.key});

  @override
  State<PrevisionsScreen> createState() => _PrevisionsScreenState();
}

class _PrevisionsScreenState extends State<PrevisionsScreen> {
  late Future<List<PrevisionResume>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<PrevisionResume>> _load() =>
      context.read<PrevisionService>().getPrevisions();

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  Future<void> _openDetail(PrevisionResume r) async {
    if (r.articleId == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PrevisionDetailScreen(
          articleId: r.articleId!,
          articleNom: r.articleNom,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.navPrevisions)),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: AsyncView<List<PrevisionResume>>(
          future: _future,
          onRetry: _refresh,
          isEmpty: (d) => d.isEmpty,
          emptyView: _empty(l),
          builder: (context, list) => ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) => _PrevisionCard(
              resume: list[i],
              onTap: () => _openDetail(list[i]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty(AppLocalizations l) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: EmptyState(
            icon: Icons.insights_rounded,
            title: l.noPrevisions,
            message: l.noPrevisionsMessage,
          ),
        ),
      ],
    );
  }
}

class _PrevisionCard extends StatelessWidget {
  final PrevisionResume resume;
  final VoidCallback onTap;

  const _PrevisionCard({required this.resume, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final risk = resume.risqueAffiche;
    final color = riskColor(risk);
    final jours = resume.joursAvantRupture;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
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
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.iconBadge),
                ),
                child: Icon(Icons.insights_rounded, color: color, size: 24),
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
                            resume.articleNom,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        StatusBadge(
                          label: risqueAfficheLabel(l, risk),
                          color: color,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Icon(Icons.inventory_2_outlined,
                            size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '${l.previsionStockCurrent}: ${resume.stockActuel}',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Icon(Icons.schedule_rounded,
                            size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            jours != null
                                ? l.previsionDaysUnit(jours)
                                : '—',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                  isRtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
