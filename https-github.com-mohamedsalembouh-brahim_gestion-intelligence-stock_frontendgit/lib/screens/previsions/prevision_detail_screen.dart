import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/prevision.dart';
import '../../services/prevision_service.dart';
import '../../widgets/async_view.dart';
import '../../widgets/indicator_card.dart';
import '../../widgets/status_badge.dart';

/// Détail d'une prévision pour un article : KPI + fiabilité + graphique de
/// l'historique de consommation hebdomadaire.
class PrevisionDetailScreen extends StatefulWidget {
  final int articleId;

  /// Nom déjà connu (affiché pendant le chargement / fallback).
  final String? articleNom;

  const PrevisionDetailScreen({
    super.key,
    required this.articleId,
    this.articleNom,
  });

  @override
  State<PrevisionDetailScreen> createState() => _PrevisionDetailScreenState();
}

class _PrevisionDetailScreenState extends State<PrevisionDetailScreen> {
  late Future<Prevision> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Prevision> _load() =>
      context.read<PrevisionService>().getPrevisionArticle(widget.articleId);

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  /// Couleur du KPI « jours avant rupture » selon l'urgence.
  Color _joursColor(int? jours) {
    if (jours == null) return AppColors.textSecondary;
    if (jours <= 7) return AppColors.error;
    if (jours <= 30) return AppColors.warning;
    return AppColors.success;
  }

  Color _fiabiliteColor(Fiabilite f) {
    switch (f) {
      case Fiabilite.faible:
        return AppColors.error;
      case Fiabilite.moyenne:
        return AppColors.warning;
      case Fiabilite.bonne:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).previsionTitle)),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: AsyncView<Prevision>(
          future: _future,
          onRetry: _refresh,
          builder: (context, p) => _content(context, p),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, Prevision p) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.lg,
          AppSpacing.lg, AppSpacing.xxl + bottomInset),
      children: [
        // ── En-tête ────────────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
            borderRadius: BorderRadius.circular(AppRadii.card),
            boxShadow: AppShadows.level1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.articleNom.isNotEmpty
                    ? p.articleNom
                    : (widget.articleNom ?? ''),
                style: textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  _headerStat(l.previsionStockCurrent, '${p.stockActuel}'),
                  Container(
                    width: 1,
                    height: 34,
                    margin: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.lg),
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                  _headerStat(l.seuilMinShort, '${p.seuilMin}'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(Icons.date_range_rounded,
                      size: 16, color: Colors.white.withValues(alpha: 0.85)),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l.previsionWindowDays(p.fenetreJours),
                    style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // ── Badge de fiabilité + texte explicatif si FAIBLE ────────────────
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.level1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.verified_outlined,
                      size: 20, color: _fiabiliteColor(p.fiabilite)),
                  const SizedBox(width: AppSpacing.sm),
                  Text(l.previsionReliability, style: textTheme.titleSmall),
                  const Spacer(),
                  StatusBadge(
                    label: fiabiliteLabel(l, p.fiabilite),
                    color: _fiabiliteColor(p.fiabilite),
                  ),
                ],
              ),
              if (p.fiabilite == Fiabilite.faible) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        l.previsionLowReliabilityHint,
                        style: textTheme.bodySmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // ── KPI ────────────────────────────────────────────────────────────
        LayoutBuilder(
          builder: (context, c) {
            final itemWidth = (c.maxWidth - AppSpacing.md) / 2;
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                for (final card in _kpiCards(l, p))
                  SizedBox(width: itemWidth, child: card),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.xxl),

        // ── Graphique de l'historique de consommation ──────────────────────
        Text(l.previsionConsoHistory, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l.previsionChartUnitHint,
          style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        _ConsoHistoryCard(prevision: p),
      ],
    );
  }

  List<Widget> _kpiCards(AppLocalizations l, Prevision p) {
    final jours = p.joursAvantRupture;
    return [
      IndicatorCard(
        label: l.previsionConsoDaily,
        value: Formatters.number(p.consommationMoyenneJournaliere),
        icon: Icons.trending_down_rounded,
        color: AppColors.primary,
      ),
      IndicatorCard(
        label: l.previsionConsoWeekly,
        value: Formatters.number(p.consommationMoyenneHebdo),
        icon: Icons.calendar_view_week_rounded,
        color: AppColors.primary,
      ),
      IndicatorCard(
        label: l.previsionDaysBeforeRupture,
        value: jours != null ? l.previsionDaysUnit(jours) : '—',
        icon: Icons.schedule_rounded,
        color: _joursColor(jours),
      ),
      IndicatorCard(
        label: l.previsionRuptureDate,
        value: Formatters.date(p.dateRuptureEstimee),
        icon: Icons.event_busy_rounded,
        color: AppColors.info,
      ),
      IndicatorCard(
        label: l.previsionReapproSuggested,
        value: '${p.quantiteReapproSuggeree}',
        icon: Icons.add_shopping_cart_rounded,
        color: AppColors.accent,
      ),
    ];
  }

  Widget _headerStat(String label, String value) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: textTheme.bodySmall
              ?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
        ),
      ],
    );
  }
}

/// Carte contenant le graphique en barres de la consommation hebdomadaire,
/// ou un message clair lorsque l'historique est insuffisant.
class _ConsoHistoryCard extends StatelessWidget {
  final Prevision prevision;
  const _ConsoHistoryCard({required this.prevision});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final points = prevision.historiqueConso;

    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.level1,
      ),
      child: !prevision.aHistorique
          ? SizedBox(
              height: 160,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.show_chart_rounded,
                        size: 40, color: AppColors.textTertiary),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l.previsionNoHistory,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          // fl_chart gère mal le RTL (axes/barres miroir) : on force le
          // graphique en LTR, les libellés restant localisés.
          : Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                height: 220,
                child: _BarChart(points: points),
              ),
            ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final List<HistoriqueConsoPoint> points;
  const _BarChart({required this.points});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final maxQ =
        points.fold<int>(0, (m, p) => p.quantite > m ? p.quantite : m);
    // Marge en haut + arrondi pour un axe lisible.
    final maxY = (maxQ <= 0 ? 1 : maxQ) * 1.2;
    // Espacement des libellés de l'axe X pour éviter le chevauchement.
    final step = (points.length / 6).ceil().clamp(1, points.length);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        minY: 0,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.textTitle,
            tooltipRoundedRadius: AppRadii.badge,
            getTooltipItem: (group, _, rod, _) {
              final p = points[group.x];
              return BarTooltipItem(
                '${Formatters.dayMonth(p.periode ?? DateTime.now())}\n',
                textTheme.labelSmall!.copyWith(color: Colors.white),
                children: [
                  TextSpan(
                    text: '${p.quantite}',
                    style: textTheme.labelMedium?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ],
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: _leftInterval(maxY),
              getTitlesWidget: (value, meta) {
                if (value != value.roundToDouble()) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 4,
                  child: Text(Formatters.number(value),
                      style: textTheme.labelSmall
                          ?.copyWith(color: AppColors.textSecondary)),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= points.length) {
                  return const SizedBox.shrink();
                }
                // Un libellé tous les [step] points (+ le dernier).
                if (i % step != 0 && i != points.length - 1) {
                  return const SizedBox.shrink();
                }
                final d = points[i].periode;
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 6,
                  child: Text(d == null ? '' : Formatters.dayMonth(d),
                      style: textTheme.labelSmall
                          ?.copyWith(color: AppColors.textSecondary)),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: _leftInterval(maxY),
          getDrawingHorizontalLine: (_) =>
              FlLine(color: AppColors.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        barGroups: [
          for (var i = 0; i < points.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: points[i].quantite.toDouble(),
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4)),
                  gradient: const LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [AppColors.primary, AppColors.accent],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  /// Intervalle « rond » pour l'axe Y (≈ 4 graduations).
  double _leftInterval(double maxY) {
    final raw = maxY / 4;
    if (raw <= 1) return 1;
    return raw.ceilToDouble();
  }
}
