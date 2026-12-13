import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../models/entrepot.dart';
import '../../models/mouvement_stock.dart';

/// Raccourcis de période pour le filtrage des mouvements.
enum DatePreset { all, today, last7, last30, custom }

/// Critères de filtrage (combinés en ET logique) de la liste des mouvements.
///
/// Le filtrage est appliqué côté client sur la liste déjà chargée
/// (cf. [matches]) afin d'éviter un appel réseau supplémentaire.
class MouvementFilters {
  final Set<TypeMouvement> types;
  final DatePreset datePreset;
  final DateTime? customStart;
  final DateTime? customEnd;
  final int? articleId;
  final int? entrepotId;

  const MouvementFilters({
    this.types = const {},
    this.datePreset = DatePreset.all,
    this.customStart,
    this.customEnd,
    this.articleId,
    this.entrepotId,
  });

  /// Au moins un critère est défini (sert à afficher le badge « filtres actifs »).
  bool get isActive =>
      types.isNotEmpty ||
      datePreset != DatePreset.all ||
      articleId != null ||
      entrepotId != null;

  /// Plage de dates effective déduite du raccourci sélectionné (null = pas de
  /// contrainte de date).
  DateTimeRange? get dateRange {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);
    switch (datePreset) {
      case DatePreset.all:
        return null;
      case DatePreset.today:
        return DateTimeRange(start: today, end: endOfToday);
      case DatePreset.last7:
        return DateTimeRange(
            start: today.subtract(const Duration(days: 6)), end: endOfToday);
      case DatePreset.last30:
        return DateTimeRange(
            start: today.subtract(const Duration(days: 29)), end: endOfToday);
      case DatePreset.custom:
        if (customStart == null || customEnd == null) return null;
        return DateTimeRange(
          start: DateTime(
              customStart!.year, customStart!.month, customStart!.day),
          end: DateTime(
              customEnd!.year, customEnd!.month, customEnd!.day, 23, 59, 59),
        );
    }
  }

  /// Vrai si [m] satisfait TOUS les critères actifs.
  bool matches(MouvementStock m) {
    if (types.isNotEmpty && !types.contains(m.type)) return false;
    final range = dateRange;
    if (range != null) {
      final d = m.dateMouvement;
      if (d == null) return false;
      if (d.isBefore(range.start) || d.isAfter(range.end)) return false;
    }
    if (articleId != null && m.articleId != articleId) return false;
    // Un transfert concerne la source ET la destination : on garde le mouvement
    // si l'entrepôt filtré correspond à l'un ou l'autre.
    if (entrepotId != null &&
        m.entrepotId != entrepotId &&
        m.entrepotDestinationId != entrepotId) {
      return false;
    }
    return true;
  }

  MouvementFilters copyWith({
    Set<TypeMouvement>? types,
    DatePreset? datePreset,
    DateTime? customStart,
    DateTime? customEnd,
    int? articleId,
    int? entrepotId,
    bool clearArticle = false,
    bool clearEntrepot = false,
  }) {
    return MouvementFilters(
      types: types ?? this.types,
      datePreset: datePreset ?? this.datePreset,
      customStart: customStart ?? this.customStart,
      customEnd: customEnd ?? this.customEnd,
      articleId: clearArticle ? null : (articleId ?? this.articleId),
      entrepotId: clearEntrepot ? null : (entrepotId ?? this.entrepotId),
    );
  }
}

/// Ouvre le bottom sheet de filtres des mouvements et renvoie les filtres
/// validés (ou `null` si l'utilisateur ferme sans appliquer).
Future<MouvementFilters?> showMouvementFiltersSheet(
  BuildContext context, {
  required MouvementFilters initial,
  required List<Article> articles,
  required List<Entrepot> entrepots,
}) {
  return showModalBottomSheet<MouvementFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _MouvementFiltersSheet(
      initial: initial,
      articles: articles,
      entrepots: entrepots,
    ),
  );
}

class _MouvementFiltersSheet extends StatefulWidget {
  final MouvementFilters initial;
  final List<Article> articles;
  final List<Entrepot> entrepots;

  const _MouvementFiltersSheet({
    required this.initial,
    required this.articles,
    required this.entrepots,
  });

  @override
  State<_MouvementFiltersSheet> createState() => _MouvementFiltersSheetState();
}

class _MouvementFiltersSheetState extends State<_MouvementFiltersSheet> {
  late MouvementFilters _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initial;
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: _draft.dateRange,
    );
    if (picked != null) {
      setState(() => _draft = _draft.copyWith(
            datePreset: DatePreset.custom,
            customStart: picked.start,
            customEnd: picked.end,
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(20, 12, 20, 20 + systemBottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(l.filtersTitle,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _draft = const MouvementFilters()),
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: Text(l.filterReset),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Type de mouvement (multi-sélection).
            _label(l.typeMouvement),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: TypeMouvement.values.map((t) {
                final selected = _draft.types.contains(t);
                return FilterChip(
                  label: Text(typeMouvementLabel(l, t)),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surfaceMuted,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textTitle,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (v) => setState(() {
                    final next = {..._draft.types};
                    v ? next.add(t) : next.remove(t);
                    _draft = _draft.copyWith(types: next);
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Période (raccourcis + plage personnalisée).
            _label(l.filterPeriod),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _presetChip(l.filterPeriodAll, DatePreset.all),
                _presetChip(l.filterPeriodToday, DatePreset.today),
                _presetChip(l.filterPeriod7Days, DatePreset.last7),
                _presetChip(l.filterPeriod30Days, DatePreset.last30),
                _presetChip(
                  _draft.datePreset == DatePreset.custom &&
                          _draft.dateRange != null
                      ? '${Formatters.date(_draft.customStart)} → '
                          '${Formatters.date(_draft.customEnd)}'
                      : l.filterPeriodCustom,
                  DatePreset.custom,
                  onTapCustom: _pickCustomRange,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Article.
            _label(l.filterArticle),
            DropdownButtonFormField<int?>(
              initialValue: _draft.articleId,
              isExpanded: true,
              decoration: InputDecoration(hintText: l.filterArticleAll),
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(l.filterArticleAll)),
                ...widget.articles.map((a) => DropdownMenuItem<int?>(
                      value: a.id,
                      child:
                          Text(a.designation, overflow: TextOverflow.ellipsis),
                    )),
              ],
              onChanged: (v) => setState(() => _draft = v == null
                  ? _draft.copyWith(clearArticle: true)
                  : _draft.copyWith(articleId: v)),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Entrepôt.
            _label(l.filterEntrepot),
            DropdownButtonFormField<int?>(
              initialValue: _draft.entrepotId,
              isExpanded: true,
              decoration: InputDecoration(hintText: l.filterEntrepotAll),
              items: [
                DropdownMenuItem<int?>(
                    value: null, child: Text(l.filterEntrepotAll)),
                ...widget.entrepots.map((e) => DropdownMenuItem<int?>(
                      value: e.id,
                      child: Text(e.nom, overflow: TextOverflow.ellipsis),
                    )),
              ],
              onChanged: (v) => setState(() => _draft = v == null
                  ? _draft.copyWith(clearEntrepot: true)
                  : _draft.copyWith(entrepotId: v)),
            ),
            const SizedBox(height: AppSpacing.xl),

            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(_draft),
              icon: const Icon(Icons.check_rounded),
              label: Text(l.filterApply),
            ),
          ],
        ),
      ),
    );
  }

  /// Puce de raccourci de période. Pour [DatePreset.custom], ouvre le sélecteur
  /// de plage au lieu de simplement activer le raccourci.
  Widget _presetChip(String label, DatePreset preset,
      {VoidCallback? onTapCustom}) {
    final selected = _draft.datePreset == preset;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surfaceMuted,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textTitle,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) {
        if (onTapCustom != null) {
          onTapCustom();
        } else {
          setState(() => _draft = _draft.copyWith(datePreset: preset));
        }
      },
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
        child: Text(text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textTitle,
                )),
      );
}
