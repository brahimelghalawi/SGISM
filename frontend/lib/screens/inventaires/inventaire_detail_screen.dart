import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../models/inventaire.dart';
import '../../models/ligne_inventaire.dart';
import '../../providers/auth_provider.dart';
import '../../services/article_service.dart';
import '../../services/inventaire_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/async_view.dart';
import '../../widgets/status_badge.dart';
import '../scanner/scanner_screen.dart';

/// Écran de comptage d'un inventaire : saisie des quantités physiques par ligne,
/// scan d'articles, récapitulatif et clôture.
class InventaireDetailScreen extends StatefulWidget {
  final int inventaireId;
  const InventaireDetailScreen({super.key, required this.inventaireId});

  @override
  State<InventaireDetailScreen> createState() => _InventaireDetailScreenState();
}

class _InventaireDetailScreenState extends State<InventaireDetailScreen> {
  late Future<Inventaire> _future;
  Inventaire? _inv;
  List<LigneInventaire> _lignes = [];
  final Map<int, TextEditingController> _controllers = {};

  /// Catalogue chargé à la demande (1re fois qu'on scanne) pour mapper codeBarre -> article.
  List<Article>? _articles;

  bool _changed = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<Inventaire> _load() async {
    final inv =
        await context.read<InventaireService>().getById(widget.inventaireId);
    _inv = inv;
    _lignes = List.of(inv.lignes);
    _syncControllers();
    return inv;
  }

  Future<void> _reload() async {
    final f = _load();
    setState(() {
      _future = f;
    });
    await f;
  }

  void _syncControllers() {
    for (final ligne in _lignes) {
      final id = ligne.id;
      if (id == null) continue;
      final c = _controllers.putIfAbsent(id, () => TextEditingController());
      c.text = ligne.quantitePhysique?.toString() ?? '';
    }
  }

  bool get _canEdit =>
      context.read<AuthProvider>().permissions.canEditInventaires;

  bool get _editable => (_inv?.enCours ?? false) && _canEdit;

  void _replaceLigne(LigneInventaire updated) {
    final i = _lignes.indexWhere((l) => l.id == updated.id);
    if (i >= 0) {
      _lignes[i] = updated;
    } else {
      _lignes.add(updated);
    }
    final id = updated.id;
    if (id != null) {
      final c = _controllers.putIfAbsent(id, () => TextEditingController());
      c.text = updated.quantitePhysique?.toString() ?? '';
    }
  }

  /// Écart affiché : calculé en direct depuis le champ si saisi, sinon valeur stockée.
  int? _displayedEcart(LigneInventaire ligne) {
    final c = _controllers[ligne.id];
    final text = c?.text.trim() ?? '';
    if (text.isEmpty) return ligne.ecart;
    final q = int.tryParse(text);
    if (q == null) return ligne.ecart;
    return q - ligne.quantiteTheorique;
  }

  Future<void> _saveLigne(LigneInventaire ligne) async {
    final l = AppLocalizations.of(context);
    final text = _controllers[ligne.id]?.text.trim() ?? '';
    if (text.isEmpty) return;
    final qte = int.tryParse(text);
    if (qte == null || qte < 0) {
      AppSnackbar.error(context, l.invalidInteger);
      return;
    }
    FocusScope.of(context).unfocus();
    try {
      final updated = await context
          .read<InventaireService>()
          .saisirLigne(_inv!.id!, ligne.id!, qte);
      if (!mounted) return;
      _changed = true;
      setState(() => _replaceLigne(updated));
      AppSnackbar.success(context, l.countSaved);
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e);
    }
  }

  // -------------------- Scan --------------------

  Future<void> _scan() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ScannerScreen()),
    );
    if (code == null || code.isEmpty || !mounted) return;
    await _handleScannedCode(code.trim());
  }

  Future<void> _handleScannedCode(String code) async {
    final l = AppLocalizations.of(context);
    try {
      _articles ??= await context.read<ArticleService>().getAll();
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e);
      return;
    }
    if (!mounted) return;

    Article? article;
    for (final a in _articles!) {
      if ((a.codeBarre ?? '').trim() == code) {
        article = a;
        break;
      }
    }
    if (article == null) {
      AppSnackbar.error(context, l.articleNotFoundForCode(code));
      return;
    }

    LigneInventaire? existing;
    for (final lg in _lignes) {
      if (lg.articleId == article.id) {
        existing = lg;
        break;
      }
    }

    if (existing != null) {
      // Article déjà listé -> ouvre directement la saisie de sa quantité physique.
      final qte = await _promptQuantity(
        title: l.enterPhysicalQuantity,
        articleName: existing.articleDesignation ?? article.designation,
        initial: existing.quantitePhysique,
      );
      if (qte == null || !mounted) return;
      await _saveScannedExisting(existing, qte);
    } else {
      // Article trouvé mais absent des lignes -> proposer de l'ajouter.
      await _promptAddArticle(article);
    }
  }

  Future<void> _saveScannedExisting(LigneInventaire ligne, int qte) async {
    final l = AppLocalizations.of(context);
    try {
      final updated = await context
          .read<InventaireService>()
          .saisirLigne(_inv!.id!, ligne.id!, qte);
      if (!mounted) return;
      _changed = true;
      setState(() => _replaceLigne(updated));
      AppSnackbar.success(context, l.countSaved);
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e);
    }
  }

  Future<void> _promptAddArticle(Article article) async {
    final l = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.addArticleToInventaire),
        content: Text(l.addArticleQuestion(article.designation)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.confirm)),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final qte = await _promptQuantity(
      title: l.enterPhysicalQuantity,
      articleName: article.designation,
      initial: null,
    );
    if (qte == null || !mounted) return;
    try {
      final added = await context
          .read<InventaireService>()
          .ajouterLigne(_inv!.id!, article.id!, qte);
      if (!mounted) return;
      _changed = true;
      setState(() => _replaceLigne(added));
      AppSnackbar.success(context, l.articleAdded);
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e);
    }
  }

  /// Boîte de dialogue de saisie d'une quantité physique. Renvoie l'entier saisi
  /// (>= 0) ou null si annulé.
  Future<int?> _promptQuantity({
    required String title,
    required String articleName,
    required int? initial,
  }) {
    final l = AppLocalizations.of(context);
    final controller =
        TextEditingController(text: initial?.toString() ?? '');
    return showDialog<int>(
      context: context,
      builder: (ctx) {
        void submit() {
          final q = int.tryParse(controller.text.trim());
          if (q == null || q < 0) {
            AppSnackbar.error(ctx, l.invalidInteger);
            return;
          }
          Navigator.pop(ctx, q);
        }

        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(articleName,
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l.quantitePhysique),
                onSubmitted: (_) => submit(),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(onPressed: submit, child: Text(l.validate)),
          ],
        );
      },
    );
  }

  // -------------------- Clôture --------------------

  Future<void> _cloturer() async {
    if (_closing) return;
    final l = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.closeInventaireConfirmTitle),
        content: Text(l.closeInventaireConfirmMessage),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.confirm)),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _closing = true);
    try {
      final resume =
          await context.read<InventaireService>().cloturer(_inv!.id!);
      if (!mounted) return;
      _changed = true;
      setState(() => _closing = false);
      AppSnackbar.success(context, l.inventaireClosed);
      await _showResume(resume);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _closing = false);
      AppSnackbar.error(context, e);
    }
  }

  Future<void> _showResume(ClotureResume resume) {
    final l = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.clotureResumeTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _resumeRow(Icons.list_alt_rounded,
                l.resumeLignesComptees(resume.nombreLignesComptees, resume.nombreLignes)),
            const SizedBox(height: 8),
            _resumeRow(Icons.difference_rounded,
                l.resumeEcartsCount(resume.nombreEcarts)),
            const SizedBox(height: 8),
            _resumeRow(Icons.tune_rounded,
                l.resumeAjustementsCount(resume.nombreAjustements)),
          ],
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l.closeDialog)),
        ],
      ),
    );
  }

  Widget _resumeRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text)),
      ],
    );
  }

  // -------------------- UI --------------------

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.inventaireDetailTitle),
        ),
        // Le scan et la clôture sont regroupés dans la barre d'actions du bas
        // (cf. _bottomBar) : toujours visibles dès l'ouverture d'un inventaire
        // EN_COURS et sans chevauchement entre les deux boutons.
        body: AsyncView<Inventaire>(
          future: _future,
          onRetry: _reload,
          builder: (context, _) => _content(),
        ),
      ),
    );
  }

  Widget _content() {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final inv = _inv!;
    final s = _statusStyle(l, inv.statut);
    final ecarts = _lignes.where((lg) => lg.comptee && lg.aEcart).length;

    return Column(
      children: [
        // En-tête : entrepôt, date, statut.
        Container(
          width: double.infinity,
          margin: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.level1,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.entrepotNom ??
                          l.entrepotNumber(inv.entrepotId ?? '—'),
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      Formatters.date(inv.dateInventaire),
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
        if (!inv.enCours)
          Container(
            width: double.infinity,
            margin: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadii.button),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline_rounded,
                    color: AppColors.info, size: 18),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(l.readOnlyInventaire,
                      style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.info,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        // Liste des lignes.
        Expanded(
          child: _lignes.isEmpty
              ? Center(
                  child: Text(l.emptyLignes,
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.textSecondary)),
                )
              : ListView.separated(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 96),
                  itemCount: _lignes.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) => _ligneTile(_lignes[i]),
                ),
        ),
        // Récapitulatif + clôture.
        _bottomBar(l, ecarts),
      ],
    );
  }

  Widget _ligneTile(LigneInventaire ligne) {
    final l = AppLocalizations.of(context);
    final ecart = _displayedEcart(ligne);
    final textTheme = Theme.of(context).textTheme;
    final ecartColor = ecart == null
        ? AppColors.textSecondary
        : ecart < 0
            ? AppColors.error
            : ecart > 0
                ? AppColors.success
                : AppColors.textSecondary;
    final controller = ligne.id != null
        ? _controllers.putIfAbsent(ligne.id!, () => TextEditingController())
        : TextEditingController();

    return Container(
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
          Text(
            ligne.articleDesignation ?? l.articleNumber(ligne.articleId ?? '—'),
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Quantité théorique (lecture seule).
              Expanded(
                child: _miniStat(l.theoriqueShort, '${ligne.quantiteTheorique}',
                    AppColors.textSecondary),
              ),
              const SizedBox(width: AppSpacing.md),
              // Quantité physique (saisie).
              Expanded(
                flex: 2,
                child: TextField(
                  controller: controller,
                  enabled: _editable,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _saveLigne(ligne),
                  decoration: InputDecoration(
                    labelText: l.physiqueShort,
                    isDense: true,
                    suffixIcon: _editable
                        ? IconButton(
                            tooltip: l.validate,
                            icon: const Icon(Icons.check_circle_rounded,
                                color: AppColors.primary),
                            onPressed: () => _saveLigne(ligne),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              // Écart calculé.
              Expanded(
                child: _miniStat(
                  l.ecartLabel,
                  ecart == null ? '—' : (ecart > 0 ? '+$ecart' : '$ecart'),
                  ecartColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.bodySmall),
        const SizedBox(height: AppSpacing.xs),
        Text(value,
            style: textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }

  Widget _bottomBar(AppLocalizations l, int ecarts) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Récapitulatif (lignes / écarts).
            Row(
              children: [
                _recapChip(Icons.list_alt_rounded, l.recapLignes,
                    '${_lignes.length}', AppColors.primary),
                const SizedBox(width: AppSpacing.lg),
                _recapChip(Icons.difference_rounded, l.recapEcarts, '$ecarts',
                    ecarts > 0 ? AppColors.error : AppColors.textSecondary),
              ],
            ),
            // Boutons d'action (inventaire EN_COURS uniquement) : Scanner et
            // Clôturer côte à côte, espacés, rendu correct en RTL.
            if (_editable) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _scan,
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: Text(l.scan),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _closing ? null : _cloturer,
                      icon: _closing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.lock_rounded),
                      label: Text(l.closeInventaire),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _recapChip(IconData icon, String label, String value, Color color) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.xs),
            Text(label, style: textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(value,
            style: textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }

  ({Color color, IconData icon, String label}) _statusStyle(
      AppLocalizations l, StatutInventaire statut) {
    switch (statut) {
      case StatutInventaire.enCours:
        return (
          color: AppColors.warning,
          icon: Icons.timelapse_rounded,
          label: l.statutEnCours
        );
      case StatutInventaire.cloture:
        return (
          color: AppColors.success,
          icon: Icons.check_circle_rounded,
          label: l.statutCloture
        );
    }
  }
}
