import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../l10n/app_localizations.dart';
import '../../models/categorie.dart';
import '../../models/entrepot.dart';

/// Filtre sur le statut de stock d'un article.
enum StockStatusFilter { all, low, ok }

/// Critères de filtrage (combinés en ET logique) de la liste des articles.
/// Appliqués côté client (le matching dépend des stocks déjà chargés, il est
/// donc réalisé dans l'écran).
class ArticleFilters {
  final int? categorieId;
  final int? entrepotId;
  final StockStatusFilter stockStatus;

  const ArticleFilters({
    this.categorieId,
    this.entrepotId,
    this.stockStatus = StockStatusFilter.all,
  });

  bool get isActive =>
      categorieId != null ||
      entrepotId != null ||
      stockStatus != StockStatusFilter.all;

  ArticleFilters copyWith({
    int? categorieId,
    int? entrepotId,
    StockStatusFilter? stockStatus,
    bool clearCategorie = false,
    bool clearEntrepot = false,
  }) {
    return ArticleFilters(
      categorieId: clearCategorie ? null : (categorieId ?? this.categorieId),
      entrepotId: clearEntrepot ? null : (entrepotId ?? this.entrepotId),
      stockStatus: stockStatus ?? this.stockStatus,
    );
  }
}

/// Ouvre le bottom sheet de filtres des articles et renvoie les filtres validés
/// (ou `null` si l'utilisateur ferme sans appliquer).
Future<ArticleFilters?> showArticleFiltersSheet(
  BuildContext context, {
  required ArticleFilters initial,
  required List<Categorie> categories,
  required List<Entrepot> entrepots,
}) {
  return showModalBottomSheet<ArticleFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ArticleFiltersSheet(
      initial: initial,
      categories: categories,
      entrepots: entrepots,
    ),
  );
}

class _ArticleFiltersSheet extends StatefulWidget {
  final ArticleFilters initial;
  final List<Categorie> categories;
  final List<Entrepot> entrepots;

  const _ArticleFiltersSheet({
    required this.initial,
    required this.categories,
    required this.entrepots,
  });

  @override
  State<_ArticleFiltersSheet> createState() => _ArticleFiltersSheetState();
}

class _ArticleFiltersSheetState extends State<_ArticleFiltersSheet> {
  late ArticleFilters _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initial;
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
                      setState(() => _draft = const ArticleFilters()),
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: Text(l.filterReset),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Catégorie.
            _label(l.fieldCategory),
            DropdownButtonFormField<int?>(
              initialValue: _draft.categorieId,
              isExpanded: true,
              decoration: InputDecoration(hintText: l.filterCategoryAll),
              items: [
                DropdownMenuItem<int?>(
                    value: null, child: Text(l.filterCategoryAll)),
                ...widget.categories.map((c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.nom, overflow: TextOverflow.ellipsis),
                    )),
              ],
              onChanged: (v) => setState(() => _draft = v == null
                  ? _draft.copyWith(clearCategorie: true)
                  : _draft.copyWith(categorieId: v)),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Entrepôt (articles ayant du stock dans cet entrepôt).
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
            const SizedBox(height: AppSpacing.lg),

            // Statut du stock.
            _label(l.filterStockStatus),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _statusChip(l.filterStockStatusAll, StockStatusFilter.all),
                _statusChip(l.stockLow, StockStatusFilter.low),
                _statusChip(l.filterStockStatusOk, StockStatusFilter.ok),
              ],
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

  Widget _statusChip(String label, StockStatusFilter status) {
    final selected = _draft.stockStatus == status;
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
      onSelected: (_) =>
          setState(() => _draft = _draft.copyWith(stockStatus: status)),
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
