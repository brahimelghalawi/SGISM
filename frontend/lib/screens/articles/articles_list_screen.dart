import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../models/categorie.dart';
import '../../models/entrepot.dart';
import '../../providers/auth_provider.dart';
import '../../services/article_service.dart';
import '../../services/categorie_service.dart';
import '../../services/entrepot_service.dart';
import '../../services/stock_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/async_view.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';
import '../shell_controller.dart';
import '../tab_refresh_mixin.dart';
import 'article_detail_screen.dart';
import 'article_filters_sheet.dart';
import 'article_form_screen.dart';

/// Vue-modèle : un article avec son stock total cumulé et l'ensemble des
/// entrepôts où il dispose de stock (> 0), utilisé par le filtre « entrepôt ».
class _ArticleRow {
  final Article article;
  final int totalStock;
  final Set<int> entrepotIds;
  _ArticleRow(this.article, this.totalStock, this.entrepotIds);

  bool get stockBas => totalStock <= article.seuilMin;
}

/// Liste des articles : recherche, badges "stock bas", pull-to-refresh.
class ArticlesListScreen extends StatefulWidget {
  const ArticlesListScreen({super.key});

  @override
  State<ArticlesListScreen> createState() => _ArticlesListScreenState();
}

class _ArticlesListScreenState extends State<ArticlesListScreen>
    with TabRefreshMixin {
  late Future<List<_ArticleRow>> _future;
  String _query = '';

  /// Filtres avancés (catégorie, entrepôt, statut de stock), combinés en ET avec
  /// la recherche texte et appliqués côté client.
  ArticleFilters _filters = const ArticleFilters();

  /// Référentiels alimentant les listes déroulantes du panneau de filtres,
  /// renseignés au chargement de la liste.
  List<Categorie> _categories = [];
  List<Entrepot> _entrepots = [];

  /// Focus de la barre de recherche, activé à la demande depuis le dashboard
  /// (bouton loupe) via [ShellController.searchRequest] ciblant cette section.
  final FocusNode _searchFocus = FocusNode();
  int _lastSearchRequest = 0;

  @override
  AppSection get tabSection => AppSection.articles;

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

  Future<List<_ArticleRow>> _load() async {
    final articleService = context.read<ArticleService>();
    final stockService = context.read<StockService>();
    final categorieService = context.read<CategorieService>();
    final entrepotService = context.read<EntrepotService>();
    final articles = await articleService.getAll();
    final stocks = await stockService.getAll();
    // Référentiels pour le panneau de filtres (catégories, entrepôts).
    _categories = await categorieService.getAll();
    _entrepots = await entrepotService.getAll();
    final totals = <int, int>{};
    final entrepotsByArticle = <int, Set<int>>{};
    for (final s in stocks) {
      if (s.articleId == null) continue;
      totals[s.articleId!] = (totals[s.articleId!] ?? 0) + s.quantite;
      // Un article « a du stock » dans un entrepôt si la quantité y est > 0.
      if (s.entrepotId != null && s.quantite > 0) {
        (entrepotsByArticle[s.articleId!] ??= <int>{}).add(s.entrepotId!);
      }
    }
    return articles
        .map((a) => _ArticleRow(
            a, totals[a.id] ?? 0, entrepotsByArticle[a.id] ?? const <int>{}))
        .toList();
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() {
      _future = f;
    });
    await f;
  }

  Future<void> _openForm({Article? article}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ArticleFormScreen(article: article)),
    );
    if (saved == true) _refresh();
  }

  /// Recherche texte et filtres avancés se combinent en ET logique.
  List<_ArticleRow> _filter(List<_ArticleRow> rows) {
    final q = _query.trim().toLowerCase();
    return rows.where((r) {
      if (!_matchesFilters(r)) return false;
      if (q.isEmpty) return true;
      final a = r.article;
      return a.designation.toLowerCase().contains(q) ||
          (a.reference?.toLowerCase().contains(q) ?? false) ||
          (a.categorieNom?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  bool _matchesFilters(_ArticleRow r) {
    if (_filters.categorieId != null &&
        r.article.categorieId != _filters.categorieId) {
      return false;
    }
    if (_filters.entrepotId != null &&
        !r.entrepotIds.contains(_filters.entrepotId)) {
      return false;
    }
    switch (_filters.stockStatus) {
      case StockStatusFilter.low:
        if (!r.stockBas) return false;
      case StockStatusFilter.ok:
        if (r.stockBas) return false;
      case StockStatusFilter.all:
        break;
    }
    return true;
  }

  Future<void> _openFilters() async {
    final result = await showArticleFiltersSheet(
      context,
      initial: _filters,
      categories: _categories,
      entrepots: _entrepots,
    );
    if (result != null) setState(() => _filters = result);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final canEdit = context.watch<AuthProvider>().permissions.canEditArticles;
    // Demande de focus venue du dashboard (bouton loupe) ciblant cette section :
    // on focalise la barre de recherche une fois la frame construite.
    final shell = context.watch<ShellController>();
    if (shell.searchTarget == AppSection.articles &&
        shell.searchRequest != _lastSearchRequest) {
      _lastSearchRequest = shell.searchRequest;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocus.requestFocus();
      });
    }
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text(l.navArticles),
        actions: [
          IconButton(
            tooltip: l.filtersTitle,
            onPressed: _openFilters,
            icon: Badge(
              isLabelVisible: _filters.isActive,
              smallSize: 9,
              backgroundColor: AppColors.warning,
              child: const Icon(Icons.filter_list_rounded),
            ),
          ),
        ],
      ),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              heroTag: 'fab_article',
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_rounded),
              label: Text(l.articleFab),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: TextField(
              focusNode: _searchFocus,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l.searchArticleHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _refresh,
              child: AsyncView<List<_ArticleRow>>(
                future: _future,
                onRetry: _refresh,
                isEmpty: (d) => d.isEmpty,
                emptyView: _empty(),
                builder: (context, rows) {
                  final filtered = _filter(rows);
                  if (filtered.isEmpty) {
                    return EmptyState(
                      icon: Icons.search_off_rounded,
                      title: l.noResults,
                      message: _query.trim().isEmpty
                          ? l.noResultsGeneric
                          : l.noResultsMessage(_query),
                    );
                  }
                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) =>
                        _ArticleCard(row: filtered[i], onTap: () async {
                      final changed =
                          await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => ArticleDetailScreen(
                              articleId: filtered[i].article.id!),
                        ),
                      );
                      if (changed == true) _refresh();
                    }),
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
    final canEdit =
        context.read<AuthProvider>().permissions.canEditArticles;
    return LayoutBuilder(
      builder: (context, _) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: l.noArticles,
              message: canEdit
                  ? l.noArticlesEditable
                  : l.noArticlesReadonly,
              action: canEdit
                  ? ElevatedButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l.addArticle),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final _ArticleRow row;
  final VoidCallback onTap;

  const _ArticleCard({required this.row, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = row.article;
    final textTheme = Theme.of(context).textTheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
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
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadii.iconBadge),
                ),
                clipBehavior: Clip.antiAlias,
                child: a.imageUrl != null && a.imageUrl!.isNotEmpty
                    ? Image.network(
                        a.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                            Icons.inventory_2_rounded,
                            color: AppColors.primary),
                      )
                    : const Icon(Icons.inventory_2_rounded,
                        color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.designation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      a.reference != null && a.reference!.isNotEmpty
                          ? l.refPrefix(a.reference!)
                          : (a.categorieNom ?? l.noCategory),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // Wrap (et non Row) : avec un prix à plusieurs chiffres, le
                    // badge passe proprement à la ligne au lieu de déborder
                    // (plus de bandeau rouge "OVERFLOWED BY x PIXELS").
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          Formatters.currency(a.prixUnitaire),
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (row.stockBas)
                          StatusBadge(
                            label: l.stockLow,
                            color: AppColors.danger,
                            icon: Icons.trending_down_rounded,
                          )
                        else
                          StatusBadge(
                            label: l.stockCount(row.totalStock),
                            color: AppColors.success,
                            icon: Icons.check_rounded,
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
