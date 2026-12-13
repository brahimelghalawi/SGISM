import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../models/entrepot.dart';
import '../../models/mouvement_stock.dart';
import '../../providers/auth_provider.dart';
import '../../services/article_service.dart';
import '../../services/entrepot_service.dart';
import '../../services/mouvement_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/async_view.dart';
import '../../widgets/empty_state.dart';
import '../shell_controller.dart';
import '../tab_refresh_mixin.dart';
import 'mouvement_filters_sheet.dart';
import 'mouvement_form_screen.dart';

/// Liste des mouvements de stock (entrées / sorties / transferts).
class MouvementsScreen extends StatefulWidget {
  const MouvementsScreen({super.key});

  @override
  State<MouvementsScreen> createState() => _MouvementsScreenState();
}

class _MouvementsScreenState extends State<MouvementsScreen>
    with TabRefreshMixin {
  late Future<List<MouvementStock>> _future;
  String _query = '';

  /// Filtres avancés (type, période, article, entrepôt), combinés en ET avec la
  /// recherche texte et appliqués côté client.
  MouvementFilters _filters = const MouvementFilters();

  /// Référentiels (articles, entrepôts) alimentant les listes déroulantes du
  /// panneau de filtres ; chargés à la première ouverture du panneau.
  List<Article> _articles = [];
  List<Entrepot> _entrepots = [];
  bool _refsLoaded = false;

  /// Focus de la barre de recherche, activé à la demande depuis le dashboard
  /// (bouton loupe) via [ShellController.searchRequest] ciblant cette section.
  final FocusNode _searchFocus = FocusNode();
  int _lastSearchRequest = 0;

  @override
  AppSection get tabSection => AppSection.mouvements;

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

  Future<List<MouvementStock>> _load() =>
      context.read<MouvementService>().getAll();

  /// Filtrage client de la liste déjà chargée. Les filtres avancés et la
  /// recherche texte se combinent en ET logique :
  ///  - filtres : type, période, article, entrepôt (cf. [MouvementFilters]) ;
  ///  - recherche : nom d'article, type (libellé localisé), entrepôt
  ///    (source / destination), motif et référence.
  List<MouvementStock> _filter(List<MouvementStock> list, AppLocalizations l) {
    final q = _query.trim().toLowerCase();
    return list.where((m) {
      if (!_filters.matches(m)) return false;
      if (q.isEmpty) return true;
      final fields = <String?>[
        m.articleDesignation,
        typeMouvementLabel(l, m.type),
        m.entrepotNom,
        m.entrepotDestinationNom,
        m.motif,
        m.reference,
      ];
      return fields.any((f) => f != null && f.toLowerCase().contains(q));
    }).toList();
  }

  /// Charge (une seule fois) les référentiels nécessaires aux listes du panneau
  /// de filtres, puis ouvre le bottom sheet et applique les filtres choisis.
  Future<void> _openFilters() async {
    if (!_refsLoaded) {
      try {
        final articleService = context.read<ArticleService>();
        final entrepotService = context.read<EntrepotService>();
        final articles = await articleService.getAll();
        final entrepots = await entrepotService.getAll();
        if (!mounted) return;
        _articles = articles;
        _entrepots = entrepots;
        _refsLoaded = true;
      } catch (e) {
        if (!mounted) return;
        AppSnackbar.error(context, e);
        return;
      }
    }
    if (!mounted) return;
    final result = await showMouvementFiltersSheet(
      context,
      initial: _filters,
      articles: _articles,
      entrepots: _entrepots,
    );
    if (result != null) setState(() => _filters = result);
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() {
      _future = f;
    });
    await f;
  }

  Future<void> _openForm() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const MouvementFormScreen()),
    );
    if (saved == true) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final canEdit = context.watch<AuthProvider>().permissions.canEditMouvements;
    // Demande de focus venue du dashboard (bouton loupe) ciblant cette section.
    final shell = context.watch<ShellController>();
    if (shell.searchTarget == AppSection.mouvements &&
        shell.searchRequest != _lastSearchRequest) {
      _lastSearchRequest = shell.searchRequest;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocus.requestFocus();
      });
    }
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text(l.navMouvements),
        actions: [
          IconButton(
            tooltip: l.filtersTitle,
            onPressed: _openFilters,
            // Badge indiquant que des filtres sont actifs.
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
              heroTag: 'fab_mouvement',
              onPressed: _openForm,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.mouvementFab),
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
                hintText: l.searchMouvementHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _refresh,
              child: AsyncView<List<MouvementStock>>(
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
                    padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) =>
                        _MouvementCard(mouvement: filtered[i]),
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
          height: MediaQuery.of(context).size.height * 0.7,
          child: EmptyState(
            icon: Icons.swap_vert_rounded,
            title: l.noMouvement,
            message: l.noMouvementMessage,
            action: ElevatedButton.icon(
              onPressed: _openForm,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.newMouvementButton),
            ),
          ),
        ),
      ],
    );
  }
}

class _MouvementCard extends StatelessWidget {
  final MouvementStock mouvement;
  const _MouvementCard({required this.mouvement});

  /// Localisation lisible : pour un TRANSFERT « source → destination »,
  /// sinon le nom de l'entrepôt concerné (chaîne vide si inconnu).
  String get _locationText {
    final source = mouvement.entrepotNom;
    if (mouvement.type == TypeMouvement.transfert &&
        mouvement.entrepotDestinationNom != null) {
      return '${source ?? '—'} → ${mouvement.entrepotDestinationNom}';
    }
    return source ?? '';
  }

  ({Color color, IconData icon, String sign}) get _style {
    switch (mouvement.type) {
      case TypeMouvement.entree:
        return (
          color: AppColors.success,
          icon: Icons.south_west_rounded,
          sign: '+'
        );
      case TypeMouvement.sortie:
        return (
          color: AppColors.danger,
          icon: Icons.north_east_rounded,
          sign: '−'
        );
      case TypeMouvement.transfert:
        return (
          color: AppColors.info,
          icon: Icons.compare_arrows_rounded,
          sign: ''
        );
      case TypeMouvement.ajustement:
        return (
          color: AppColors.warning,
          icon: Icons.tune_rounded,
          sign: ''
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final s = _style;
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
              color: s.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadii.iconBadge),
            ),
            child: Icon(s.icon, color: s.color, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mouvement.articleDesignation ??
                      l.articleNumber(mouvement.articleId ?? '—'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                // Numéro de référence du mouvement (discret, en légende sous
                // l'article). Affiché seulement s'il existe (anciens mouvements null).
                if (mouvement.reference != null &&
                    mouvement.reference!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    l.refPrefix(mouvement.reference!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${typeMouvementLabel(l, mouvement.type)}'
                  '${_locationText.isNotEmpty ? '  •  $_locationText' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
                if (mouvement.motif != null &&
                    mouvement.motif!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    mouvement.motif!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${s.sign}${mouvement.quantite}',
                style: textTheme.titleMedium?.copyWith(
                  color: s.color,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                Formatters.date(mouvement.dateMouvement),
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
