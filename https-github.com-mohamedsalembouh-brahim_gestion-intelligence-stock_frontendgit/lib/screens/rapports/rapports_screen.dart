import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/mouvement_stock.dart' show TypeMouvement;
import '../../models/rapport.dart';
import '../../providers/auth_provider.dart';
import '../../services/rapport_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/indicator_card.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/status_badge.dart';
import 'rapport_pdf.dart';

/// Toutes les données d'un rapport chargées ensemble (un seul `Future`).
class _RapportData {
  final RapportSynthese synthese;
  final List<MouvementParJour> mouvementsParJour;
  final List<MouvementParType> mouvementsParType;
  final List<TopArticle> topArticles;
  final List<ValeurParCategorie> valeurParCategorie;
  final List<ArticleSousSeuil> articlesSousSeuil;

  _RapportData({
    required this.synthese,
    required this.mouvementsParJour,
    required this.mouvementsParType,
    required this.topArticles,
    required this.valeurParCategorie,
    required this.articlesSousSeuil,
  });

  /// Vrai si l'entreprise n'a strictement aucune donnée exploitable.
  bool get isEmpty =>
      synthese.isEmpty &&
      mouvementsParType.every((t) => t.nombre == 0) &&
      topArticles.isEmpty &&
      valeurParCategorie.isEmpty &&
      articlesSousSeuil.isEmpty;
}

/// Écran « Rapports » : synthèse chiffrée + graphiques décisionnels + export PDF.
///
/// Destiné à l'ADMIN, au GESTIONNAIRE et surtout au DÉCIDEUR. Toutes les
/// agrégations sont calculées côté backend (cf. [RapportService]).
class RapportsScreen extends StatefulWidget {
  const RapportsScreen({super.key});

  @override
  State<RapportsScreen> createState() => _RapportsScreenState();
}

class _RapportsScreenState extends State<RapportsScreen> {
  /// Fenêtres d'analyse proposées par le sélecteur de période (en jours).
  static const List<int> _periodes = [7, 30, 90];

  int _jours = RapportService.defaultJours;
  late Future<_RapportData> _future;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_RapportData> _load() async {
    final s = context.read<RapportService>();
    final results = await Future.wait([
      s.getSynthese(),
      s.getMouvementsParJour(jours: _jours),
      s.getMouvementsParType(jours: _jours),
      s.getTopArticles(critere: 'sorties', jours: _jours, limit: 10),
      s.getValeurParCategorie(),
      s.getArticlesSousSeuil(),
    ]);
    return _RapportData(
      synthese: results[0] as RapportSynthese,
      mouvementsParJour: results[1] as List<MouvementParJour>,
      mouvementsParType: results[2] as List<MouvementParType>,
      topArticles: results[3] as List<TopArticle>,
      valeurParCategorie: results[4] as List<ValeurParCategorie>,
      articlesSousSeuil: results[5] as List<ArticleSousSeuil>,
    );
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  void _setPeriode(int jours) {
    if (jours == _jours) return;
    setState(() {
      _jours = jours;
      _future = _load();
    });
  }

  /// Génère et ouvre l'aperçu/partage du PDF à partir des données déjà chargées.
  Future<void> _exportPdf(_RapportData data) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    final l = AppLocalizations.of(context);
    final auth = context.read<AuthProvider>();
    final entreprise = auth.user?.entrepriseNom ?? '';
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    try {
      await RapportPdf.generateAndShare(
        l: l,
        entreprise: entreprise,
        jours: _jours,
        rtl: isRtl,
        synthese: data.synthese,
        mouvementsParJour: data.mouvementsParJour,
        mouvementsParType: data.mouvementsParType,
        topArticles: data.topArticles,
        valeurParCategorie: data.valeurParCategorie,
        articlesSousSeuil: data.articlesSousSeuil,
      );
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.rapportsTitle)),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: FutureBuilder<_RapportData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingView();
            }
            if (snapshot.hasError) {
              return ErrorView(error: snapshot.error!, onRetry: _refresh);
            }
            final data = snapshot.data;
            if (data == null) {
              return ErrorView(error: l.noDataReceived, onRetry: _refresh);
            }
            return _content(context, l, data);
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, AppLocalizations l, _RapportData data) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl + bottomInset),
      children: [
        _PeriodSelector(
          periodes: _periodes,
          selected: _jours,
          onChanged: _setPeriode,
        ),
        const SizedBox(height: AppSpacing.lg),
        _ExportButton(
          loading: _exporting,
          onPressed: () => _exportPdf(data),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (data.isEmpty)
          _emptyState(l)
        else ...[
          _SectionTitle(title: l.rapportSectionSynthese),
          const SizedBox(height: AppSpacing.md),
          _SyntheseGrid(synthese: data.synthese),
          const SizedBox(height: AppSpacing.xxl),
          _SectionTitle(
            title: l.rapportSectionMouvementsParJour,
            subtitle: l.rapportMouvementsParJourHint,
          ),
          const SizedBox(height: AppSpacing.md),
          _ChartCard(
            child: _MouvementsParJourChart(points: data.mouvementsParJour),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _SectionTitle(title: l.rapportSectionRepartitionType),
          const SizedBox(height: AppSpacing.md),
          _ChartCard(
            child: _MouvementsParTypeChart(points: data.mouvementsParType),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _SectionTitle(
            title: l.rapportSectionTopArticles,
            subtitle: l.rapportTopArticlesHint,
          ),
          const SizedBox(height: AppSpacing.md),
          _ChartCard(child: _TopArticlesChart(items: data.topArticles)),
          const SizedBox(height: AppSpacing.xxl),
          _SectionTitle(
            title: l.rapportSectionValeurCategorie,
            subtitle: l.rapportValeurCategorieHint,
          ),
          const SizedBox(height: AppSpacing.md),
          _ChartCard(child: _ValeurCategorieChart(items: data.valeurParCategorie)),
          const SizedBox(height: AppSpacing.xxl),
          _SectionTitle(title: l.rapportSectionReappro),
          const SizedBox(height: AppSpacing.md),
          _ReapproList(items: data.articlesSousSeuil),
        ],
      ],
    );
  }

  Widget _emptyState(AppLocalizations l) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: EmptyState(
        icon: Icons.bar_chart_rounded,
        title: l.rapportEmptyTitle,
        message: l.rapportEmptyMessage,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sélecteur de période
// ─────────────────────────────────────────────────────────────────────────────

class _PeriodSelector extends StatelessWidget {
  final List<int> periodes;
  final int selected;
  final ValueChanged<int> onChanged;

  const _PeriodSelector({
    required this.periodes,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(Icons.date_range_rounded,
            size: 18, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.sm),
        Text(l.rapportPeriod, style: textTheme.bodyMedium),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(AppRadii.button),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final j in periodes)
                _segment(context, l, j, j == selected),
            ],
          ),
        ),
      ],
    );
  }

  Widget _segment(
      BuildContext context, AppLocalizations l, int jours, bool active) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: active ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.badge),
      child: InkWell(
        onTap: () => onChanged(jours),
        borderRadius: BorderRadius.circular(AppRadii.badge),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Text(
            l.rapportDaysShort(jours),
            style: textTheme.labelMedium?.copyWith(
              color: active ? Colors.white : AppColors.textSecondary,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExportButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onPressed;

  const _ExportButton({required this.loading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: loading ? null : onPressed,
        icon: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.picture_as_pdf_rounded),
        label: Text(loading ? l.rapportsExporting : l.rapportsExportPdf),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Briques communes (titres de section, carte de graphique, message vide)
// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _SectionTitle({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.titleMedium),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style:
                textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  final Widget child;
  const _ChartCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.level1,
      ),
      child: child,
    );
  }
}

/// Message « pas assez de données » centré, à la place d'un graphe vide.
class _NoChartData extends StatelessWidget {
  const _NoChartData();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      height: 160,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.show_chart_rounded,
                size: 40, color: AppColors.textTertiary),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l.rapportNoData,
              textAlign: TextAlign.center,
              style:
                  textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pastille de légende (carré coloré + libellé).
class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label,
            style:
                textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// a) Synthèse (KPI)
// ─────────────────────────────────────────────────────────────────────────────

class _SyntheseGrid extends StatelessWidget {
  final RapportSynthese synthese;
  const _SyntheseGrid({required this.synthese});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cards = <Widget>[
      IndicatorCard(
        label: l.rapportKpiArticles,
        value: Formatters.number(synthese.nbArticles),
        icon: Icons.inventory_2_rounded,
        color: AppColors.primary,
      ),
      IndicatorCard(
        label: l.rapportKpiValeurStock,
        value: Formatters.compactCurrency(synthese.valeurStockTotale),
        icon: Icons.savings_rounded,
        color: AppColors.accent,
      ),
      IndicatorCard(
        label: l.rapportKpiAlertesActives,
        value: Formatters.number(synthese.nbAlertesActives),
        icon: Icons.notifications_rounded,
        color: AppColors.warning,
      ),
      IndicatorCard(
        label: l.rapportKpiSousSeuil,
        value: Formatters.number(synthese.nbArticlesSousSeuil),
        icon: Icons.warning_amber_rounded,
        color: AppColors.error,
      ),
      IndicatorCard(
        label: l.rapportKpiMouvements30j,
        value: Formatters.number(synthese.nbMouvements30j),
        icon: Icons.swap_vert_rounded,
        color: AppColors.info,
      ),
      IndicatorCard(
        label: l.rapportKpiEntrepots,
        value: Formatters.number(synthese.nbEntrepots),
        icon: Icons.warehouse_rounded,
        color: AppColors.violet,
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final itemWidth = (c.maxWidth - AppSpacing.md) / 2;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final card in cards) SizedBox(width: itemWidth, child: card),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// b) Mouvements par jour (barres groupées entrées vs sorties)
// ─────────────────────────────────────────────────────────────────────────────

class _MouvementsParJourChart extends StatelessWidget {
  final List<MouvementParJour> points;
  const _MouvementsParJourChart({required this.points});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hasData =
        points.any((p) => p.quantiteEntree > 0 || p.quantiteSortie > 0);
    if (!hasData) return const _NoChartData();

    final maxQ = points.fold<int>(0, (m, p) {
      final localMax =
          p.quantiteEntree > p.quantiteSortie ? p.quantiteEntree : p.quantiteSortie;
      return localMax > m ? localMax : m;
    });
    final maxY = (maxQ <= 0 ? 1 : maxQ) * 1.2;
    final step = (points.length / 6).ceil().clamp(1, points.length);

    return Column(
      children: [
        // fl_chart gère mal le RTL (axes/barres miroir) : on force le graphe en
        // LTR ; les libellés (dates, légende) restent localisés.
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: 240,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                minY: 0,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.textTitle,
                    tooltipRoundedRadius: AppRadii.badge,
                    getTooltipItem: (group, _, rod, rodIndex) {
                      final p = points[group.x];
                      final isEntree = rodIndex == 0;
                      final label = isEntree ? l.rapportEntrees : l.rapportSorties;
                      final qty = isEntree ? p.quantiteEntree : p.quantiteSortie;
                      return BarTooltipItem(
                        '${Formatters.dayMonth(p.date ?? DateTime.now())}\n',
                        textTheme.labelSmall!.copyWith(color: Colors.white),
                        children: [
                          TextSpan(
                            text: '$label: ${Formatters.number(qty)}',
                            style: textTheme.labelMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: _interval(maxY),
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
                        if (i % step != 0 && i != points.length - 1) {
                          return const SizedBox.shrink();
                        }
                        final d = points[i].date;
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
                  horizontalInterval: _interval(maxY),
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
                          toY: points[i].quantiteEntree.toDouble(),
                          width: 6,
                          color: AppColors.success,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3)),
                        ),
                        BarChartRodData(
                          toY: points[i].quantiteSortie.toDouble(),
                          width: 6,
                          color: AppColors.error,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.center,
          children: [
            _LegendDot(color: AppColors.success, label: l.rapportEntrees),
            _LegendDot(color: AppColors.error, label: l.rapportSorties),
          ],
        ),
      ],
    );
  }

  double _interval(double maxY) {
    final raw = maxY / 4;
    if (raw <= 1) return 1;
    return raw.ceilToDouble();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// c) Répartition par type (donut)
// ─────────────────────────────────────────────────────────────────────────────

/// Couleur sémantique stable associée à un type de mouvement.
Color typeColor(TypeMouvement type) {
  switch (type) {
    case TypeMouvement.entree:
      return AppColors.success;
    case TypeMouvement.sortie:
      return AppColors.error;
    case TypeMouvement.transfert:
      return AppColors.violet;
    case TypeMouvement.ajustement:
      return AppColors.info;
  }
}

class _MouvementsParTypeChart extends StatelessWidget {
  final List<MouvementParType> points;
  const _MouvementsParTypeChart({required this.points});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final visible = points.where((p) => p.nombre > 0).toList();
    final total = visible.fold<int>(0, (s, p) => s + p.nombre);
    if (total <= 0) return const _NoChartData();

    return Row(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: 170,
            width: 170,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 42,
                sections: [
                  for (final p in visible)
                    PieChartSectionData(
                      value: p.nombre.toDouble(),
                      color: typeColor(p.typeMouvement),
                      title: '${(p.nombre / total * 100).round()}%',
                      radius: 36,
                      titleStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final p in visible)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _LegendDot(
                    color: typeColor(p.typeMouvement),
                    label:
                        '${typeMouvementLabel(l, p.typeMouvement)}  ·  ${Formatters.number(p.nombre)}',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// d) Top articles (barres horizontales)
// ─────────────────────────────────────────────────────────────────────────────

class _TopArticlesChart extends StatelessWidget {
  final List<TopArticle> items;
  const _TopArticlesChart({required this.items});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final visible = items.where((e) => e.valeur > 0).toList();
    if (visible.isEmpty) return const _NoChartData();

    final maxV = visible.fold<double>(0, (m, e) => e.valeur > m ? e.valeur : m);
    final safeMax = maxV <= 0 ? 1.0 : maxV;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        e.articleNom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      Formatters.number(e.valeur),
                      style: textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.badge),
                  child: LinearProgressIndicator(
                    value: (e.valeur / safeMax).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppColors.surfaceMuted,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// e) Valeur par catégorie (donut + légende avec valeurs)
// ─────────────────────────────────────────────────────────────────────────────

/// Palette qualitative dérivée du thème pour distinguer les catégories.
const List<Color> _categoryPalette = [
  AppColors.primary,
  AppColors.accent,
  AppColors.info,
  AppColors.violet,
  AppColors.success,
  AppColors.warning,
  AppColors.primaryLight,
  AppColors.error,
];

class _ValeurCategorieChart extends StatelessWidget {
  final List<ValeurParCategorie> items;
  const _ValeurCategorieChart({required this.items});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final visible = items.where((e) => e.valeur > 0).toList();
    final total = visible.fold<double>(0, (s, e) => s + e.valeur);
    if (total <= 0) return const _NoChartData();

    String nomOf(ValeurParCategorie e) =>
        e.categorieId == null ? l.rapportSansCategorie : e.categorieNom;

    return Column(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 52,
                    sections: [
                      for (var i = 0; i < visible.length; i++)
                        PieChartSectionData(
                          value: visible[i].valeur,
                          color: _categoryPalette[i % _categoryPalette.length],
                          showTitle: false,
                          radius: 30,
                        ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.rapportTotal,
                        style: textTheme.bodySmall
                            ?.copyWith(color: AppColors.textSecondary)),
                    Text(
                      Formatters.compactCurrency(total),
                      style: textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Column(
          children: [
            for (var i = 0; i < visible.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    _LegendDot(
                      color: _categoryPalette[i % _categoryPalette.length],
                      label: nomOf(visible[i]),
                    ),
                    const Spacer(),
                    Text(
                      Formatters.currency(visible[i].valeur),
                      style: textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// f) À réapprovisionner (liste + StatusBadge)
// ─────────────────────────────────────────────────────────────────────────────

class _ReapproList extends StatelessWidget {
  final List<ArticleSousSeuil> items;
  const _ReapproList({required this.items});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.successSoft,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(l.rapportNoReappro, style: textTheme.bodyMedium),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final a in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _ReapproCard(article: a),
          ),
      ],
    );
  }
}

class _ReapproCard extends StatelessWidget {
  final ArticleSousSeuil article;
  const _ReapproCard({required this.article});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    // Rupture totale (stock nul) = rouge ; sinon sous le seuil = orange.
    final rupture = article.stockTotal <= 0;
    final color = rupture ? AppColors.error : AppColors.warning;
    final statusLabel =
        rupture ? l.rapportStatusRupture : l.rapportStatusSousSeuil;

    return Container(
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
                        article.articleNom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge(label: statusLabel, color: color),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(Icons.inventory_2_outlined,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.xs),
                    Text('${l.rapportStock}: ${Formatters.number(article.stockTotal)}',
                        style: textTheme.bodySmall),
                    const SizedBox(width: AppSpacing.md),
                    Icon(Icons.flag_outlined,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.xs),
                    Text('${l.rapportSeuil}: ${Formatters.number(article.seuilMin)}',
                        style: textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${l.rapportManque}: ${Formatters.number(article.manque)}',
                  style: textTheme.bodySmall?.copyWith(
                      color: color, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
