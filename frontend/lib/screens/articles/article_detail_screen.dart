import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../models/stock.dart';
import '../../providers/auth_provider.dart';
import '../../services/article_service.dart';
import '../../services/stock_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/async_view.dart';
import '../../widgets/status_badge.dart';
import '../previsions/prevision_detail_screen.dart';
import 'article_form_screen.dart';

class _Detail {
  final Article article;
  final List<Stock> stocks;
  _Detail(this.article, this.stocks);

  int get total => stocks.fold(0, (sum, s) => sum + s.quantite);
  bool get stockBas => total <= article.seuilMin;
}

/// Détail d'un article : infos complètes + stock par entrepôt + actions.
class ArticleDetailScreen extends StatefulWidget {
  final int articleId;
  const ArticleDetailScreen({super.key, required this.articleId});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  late Future<_Detail> _future;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Detail> _load() async {
    final articleService = context.read<ArticleService>();
    final stockService = context.read<StockService>();
    final article = await articleService.getById(widget.articleId);
    final stocks = await stockService.getByArticle(widget.articleId);
    return _Detail(article, stocks);
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() {
      _future = f;
    });
    await f;
  }

  Future<void> _edit(Article article) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ArticleFormScreen(article: article)),
    );
    if (saved == true) {
      _changed = true;
      _refresh();
    }
  }

  Future<void> _delete(Article article) async {
    final l = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteArticleTitle),
        content: Text(l.deleteArticleMessage(article.designation)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    if (!mounted) return;
    try {
      await context.read<ArticleService>().delete(article.id!);
      if (!mounted) return;
      AppSnackbar.success(context, l.articleDeleted);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e);
    }
  }

  /// Affiche un dialogue avec le QR de l'article — utile pour l'étiqueter.
  ///
  /// La valeur encodée est le `codeBarre` (en priorité, pour rester COHÉRENT
  /// avec le scan d'inventaire qui matche les articles par codeBarre), sinon la
  /// `reference` en secours. On n'ouvre jamais [QrImageView] avec une chaîne
  /// vide (il ne rendrait rien) : si l'article n'a ni l'un ni l'autre, le
  /// dialogue affiche un message clair. Le dialogue s'ouvre dans TOUS les cas
  /// pour que le bouton produise toujours un retour visible.
  Future<void> _showQr(Article article) async {
    final l = AppLocalizations.of(context);
    final codeBarre = article.codeBarre?.trim() ?? '';
    final reference = article.reference?.trim() ?? '';
    final data = codeBarre.isNotEmpty ? codeBarre : reference;
    final hasData = data.isNotEmpty;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: hasData
              ? [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadii.button),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: SizedBox(
                      width: 220,
                      height: 220,
                      child: QrImageView(
                        data: data,
                        version: QrVersions.auto,
                        size: 220,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: AppColors.primary,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    article.designation,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    data,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ]
              : [
                  const Icon(Icons.qr_code_2_rounded,
                      size: 44, color: AppColors.textSecondary),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    article.designation,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l.noCodeForQr,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
        ),
        actions: [
          if (hasData)
            TextButton.icon(
              onPressed: () => _exportQrPdf(article, data),
              icon: const Icon(Icons.print_rounded),
              label: Text('${l.exportLabel} / ${l.printLabel}'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.closeDialog),
          ),
        ],
      ),
    );
  }

  /// Génère un PDF imprimable (QR centré + nom de l'article + valeur encodée)
  /// puis ouvre la boîte d'impression / partage du système.
  Future<void> _exportQrPdf(Article article, String data) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a6,
        build: (ctx) => pw.Center(
          child: pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: data,
                width: 200,
                height: 200,
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                article.designation,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                    fontSize: 20, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                data,
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
    try {
      await Printing.layoutPdf(
        onLayout: (format) async => doc.save(),
        name: 'QR-${article.designation}',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).articleDetailTitle),
        ),
        body: AsyncView<_Detail>(
          future: _future,
          onRetry: _refresh,
          builder: (context, d) => _content(context, d),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, _Detail d) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final a = d.article;
    // Marge basse = espacement + barre système, pour que les boutons d'action
    // (Modifier / Supprimer) restent visibles et cliquables sur tous les
    // appareils (ex : Samsung A05).
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl + bottomInset),
      children: [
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
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadii.card),
                ),
                clipBehavior: Clip.antiAlias,
                child: a.imageUrl != null && a.imageUrl!.isNotEmpty
                    ? Image.network(a.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                            Icons.inventory_2_rounded,
                            color: Colors.white,
                            size: 32))
                    : const Icon(Icons.inventory_2_rounded,
                        color: Colors.white, size: 32),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.designation,
                      style: textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      a.reference != null && a.reference!.isNotEmpty
                          ? l.refPrefix(a.reference!)
                          : l.noReference,
                      style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85)),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      Formatters.currency(a.prixUnitaire),
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: _statTile(l.stockTotal, '${d.total} ${a.unite ?? ''}',
                  d.stockBas ? AppColors.error : AppColors.success),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _statTile(
                  l.seuilMinShort, '${a.seuilMin}', AppColors.info),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () => _showQr(a),
          icon: const Icon(Icons.qr_code_2_rounded),
          label: Text(l.showQr),
        ),
        if (context.watch<AuthProvider>().permissions.canViewPrevisions &&
            a.id != null) ...[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PrevisionDetailScreen(
                  articleId: a.id!,
                  articleNom: a.designation,
                ),
              ),
            ),
            icon: const Icon(Icons.insights_rounded),
            label: Text(l.previsionShowButton),
          ),
        ],
        if (d.stockBas) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadii.button),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppColors.error),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l.stockBelowThreshold,
                    style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.error, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
        _sectionTitle(l.informations),
        const SizedBox(height: AppSpacing.sm),
        _infoCard([
          _infoRow(l.fieldCategory, a.categorieNom ?? '—'),
          _infoRow(l.fieldUnit, a.unite ?? '—'),
          _infoRow(l.fieldBarcode, a.codeBarre ?? '—'),
          _infoRow(l.fieldDescription, a.description ?? '—'),
        ]),
        const SizedBox(height: AppSpacing.xxl),
        _sectionTitle(l.stockByWarehouse),
        const SizedBox(height: AppSpacing.sm),
        if (d.stocks.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadii.button),
            ),
            child: Row(
              children: [
                const Icon(Icons.warehouse_outlined,
                    color: AppColors.textSecondary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(l.noStockForArticle,
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.textSecondary)),
                ),
              ],
            ),
          )
        else
          ...d.stocks.map((s) => _stockRow(s, a, l)),
        if (context.watch<AuthProvider>().permissions.canEditArticles) ...[
          const SizedBox(height: AppSpacing.xxl),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _edit(a),
                  icon: const Icon(Icons.edit_rounded),
                  label: Text(l.modify),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.error),
                  onPressed: () => _delete(a),
                  icon: const Icon(Icons.delete_rounded),
                  label: Text(l.delete),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _statTile(String label, String value, Color color) {
    final textTheme = Theme.of(context).textTheme;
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
          Text(value, style: textTheme.bodyLarge?.copyWith(color: color)),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) =>
      Text(text, style: Theme.of(context).textTheme.titleMedium);

  Widget _infoCard(List<Widget> rows) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.level1,
      ),
      child: Column(children: rows),
    );
  }

  Widget _infoRow(String label, String value) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(value,
                style: textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _stockRow(Stock s, Article a, AppLocalizations l) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.level1,
      ),
      child: Row(
        children: [
          const Icon(Icons.warehouse_rounded,
              color: AppColors.primary, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(s.entrepotNom ?? l.entrepotNumber(s.entrepotId ?? '—'),
                style: textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
          // Répartition interne par entrepôt : couleur neutre, le seuil ne
          // s'applique qu'au stock TOTAL (cf. _statTile / d.stockBas).
          StatusBadge(
            label: '${s.quantite} ${a.unite ?? ''}',
            color: AppColors.textTitle,
          ),
        ],
      ),
    );
  }
}
