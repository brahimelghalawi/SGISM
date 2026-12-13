import 'package:flutter/material.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/rapport.dart';

/// Génération du PDF du rapport de stock.
///
/// Choix d'implémentation : le PDF est composé de **tableaux de données**
/// (synthèse, mouvements résumés, répartition par type, top articles, valeur par
/// catégorie, à réapprovisionner) plutôt que d'images de graphiques. C'est
/// l'approche la plus fiable multiplateforme (pas de capture `RepaintBoundary`
/// dépendante du rendu écran) et elle produit un document net, imprimable et
/// lisible. Tous les libellés sont traduits dans la langue active ; en arabe, le
/// document est rendu en RTL avec une police Unicode (Cairo) couvrant l'arabe.
class RapportPdf {
  RapportPdf._();

  static PdfColor _c(Color c) => PdfColor.fromInt(c.toARGB32());

  /// Construit le PDF puis ouvre l'aperçu/impression/partage du système.
  static Future<void> generateAndShare({
    required AppLocalizations l,
    required String entreprise,
    required int jours,
    required bool rtl,
    required RapportSynthese synthese,
    required List<MouvementParJour> mouvementsParJour,
    required List<MouvementParType> mouvementsParType,
    required List<TopArticle> topArticles,
    required List<ValeurParCategorie> valeurParCategorie,
    required List<ArticleSousSeuil> articlesSousSeuil,
  }) async {
    // Police Unicode pour l'arabe (et fallback élégant pour le latin). En LTR on
    // garde la police par défaut (aucune dépendance réseau).
    pw.ThemeData? theme;
    if (rtl) {
      try {
        theme = pw.ThemeData.withFont(
          base: await PdfGoogleFonts.cairoRegular(),
          bold: await PdfGoogleFonts.cairoBold(),
        );
      } catch (_) {
        theme = null; // Réseau indisponible : police par défaut (latin).
      }
    }

    final doc = pw.Document();
    final now = DateTime.now();

    final primary = _c(AppColors.primary);
    final headerBg = _c(AppColors.primary);
    final zebra = _c(AppColors.surfaceMuted);
    final border = _c(AppColors.border);

    pw.Widget sectionTitle(String text) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 18, bottom: 6),
          child: pw.Text(
            text,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: primary,
            ),
          ),
        );

    pw.Widget table(List<String> headers, List<List<String>> rows) {
      return pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        border: pw.TableBorder.all(color: border, width: 0.5),
        headerStyle: pw.TextStyle(
          color: PdfColors.white,
          fontWeight: pw.FontWeight.bold,
          fontSize: 10,
        ),
        headerDecoration: pw.BoxDecoration(color: headerBg),
        cellStyle: const pw.TextStyle(fontSize: 9),
        rowDecoration: pw.BoxDecoration(color: zebra),
        oddRowDecoration: const pw.BoxDecoration(color: PdfColors.white),
        cellAlignment: pw.Alignment.centerLeft,
        cellPadding:
            const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      );
    }

    // ── Synthèse (Indicateur / Valeur) ──────────────────────────────────────
    final syntheseRows = <List<String>>[
      [l.rapportKpiArticles, Formatters.number(synthese.nbArticles)],
      [l.rapportKpiValeurStock, Formatters.currency(synthese.valeurStockTotale)],
      [l.rapportKpiAlertesActives, Formatters.number(synthese.nbAlertesActives)],
      [l.rapportKpiSousSeuil, Formatters.number(synthese.nbArticlesSousSeuil)],
      [l.rapportKpiMouvements30j, Formatters.number(synthese.nbMouvements30j)],
      [l.rapportKpiEntrepots, Formatters.number(synthese.nbEntrepots)],
    ];

    // ── Mouvements par jour (jours avec activité + total) ───────────────────
    final actifs = mouvementsParJour
        .where((p) => p.quantiteEntree > 0 || p.quantiteSortie > 0)
        .toList();
    final totalEntrees =
        mouvementsParJour.fold<int>(0, (s, p) => s + p.quantiteEntree);
    final totalSorties =
        mouvementsParJour.fold<int>(0, (s, p) => s + p.quantiteSortie);
    final mouvementsRows = <List<String>>[
      for (final p in actifs)
        [
          Formatters.date(p.date),
          Formatters.number(p.quantiteEntree),
          Formatters.number(p.quantiteSortie),
        ],
      [
        l.rapportTotal,
        Formatters.number(totalEntrees),
        Formatters.number(totalSorties),
      ],
    ];

    // ── Répartition par type ────────────────────────────────────────────────
    final typeRows = <List<String>>[
      for (final p in mouvementsParType.where((e) => e.nombre > 0))
        [
          typeMouvementLabel(l, p.typeMouvement),
          Formatters.number(p.nombre),
          Formatters.number(p.quantiteTotale),
        ],
    ];

    // ── Top articles ────────────────────────────────────────────────────────
    final topRows = <List<String>>[
      for (final e in topArticles.where((e) => e.valeur > 0))
        [e.articleNom, Formatters.number(e.valeur)],
    ];

    // ── Valeur par catégorie ────────────────────────────────────────────────
    final categorieRows = <List<String>>[
      for (final e in valeurParCategorie.where((e) => e.valeur > 0))
        [
          e.categorieId == null ? l.rapportSansCategorie : e.categorieNom,
          Formatters.currency(e.valeur),
        ],
    ];

    // ── À réapprovisionner ──────────────────────────────────────────────────
    final reapproRows = <List<String>>[
      for (final a in articlesSousSeuil)
        [
          a.articleNom,
          Formatters.number(a.stockTotal),
          Formatters.number(a.seuilMin),
          Formatters.number(a.manque),
        ],
    ];

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          theme: theme,
          textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
          margin: const pw.EdgeInsets.all(28),
        ),
        header: (ctx) => ctx.pageNumber == 1
            ? pw.SizedBox()
            : pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Text(l.rapportPdfHeading,
                    style: pw.TextStyle(color: primary, fontSize: 9)),
              ),
        footer: (ctx) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 8),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(l.rapportPdfFooter,
                  style:
                      const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
              pw.Text('${ctx.pageNumber}/${ctx.pagesCount}',
                  style:
                      const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
            ],
          ),
        ),
        build: (ctx) => [
          // En-tête du document
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: primary,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  l.rapportPdfHeading,
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                if (entreprise.isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(entreprise,
                      style: const pw.TextStyle(
                          color: PdfColors.white, fontSize: 12)),
                ],
                pw.SizedBox(height: 8),
                pw.Text(
                  '${l.rapportPdfEditionDate}: ${Formatters.dateTime(now)}',
                  style: const pw.TextStyle(
                      color: PdfColors.white, fontSize: 10),
                ),
                pw.Text(
                  '${l.rapportPdfPeriod}: ${l.rapportDaysShort(jours)}',
                  style: const pw.TextStyle(
                      color: PdfColors.white, fontSize: 10),
                ),
              ],
            ),
          ),

          sectionTitle(l.rapportSectionSynthese),
          table([l.rapportPdfColIndicateur, l.rapportPdfColValeur], syntheseRows),

          sectionTitle(l.rapportSectionMouvementsParJour),
          table(
            [l.rapportPdfColDate, l.rapportEntrees, l.rapportSorties],
            mouvementsRows,
          ),

          sectionTitle(l.rapportSectionRepartitionType),
          if (typeRows.isEmpty)
            pw.Text(l.rapportNoData,
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey))
          else
            table(
              [
                l.rapportPdfColType,
                l.rapportPdfColNombre,
                l.rapportPdfColQuantite
              ],
              typeRows,
            ),

          sectionTitle(l.rapportSectionTopArticles),
          if (topRows.isEmpty)
            pw.Text(l.rapportNoData,
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey))
          else
            table([l.rapportPdfColArticle, l.rapportSorties], topRows),

          sectionTitle(l.rapportSectionValeurCategorie),
          if (categorieRows.isEmpty)
            pw.Text(l.rapportNoData,
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey))
          else
            table(
              [l.rapportPdfColCategorie, l.rapportPdfColValeur],
              categorieRows,
            ),

          sectionTitle(l.rapportSectionReappro),
          if (reapproRows.isEmpty)
            pw.Text(l.rapportNoReappro,
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey))
          else
            table(
              [
                l.rapportPdfColArticle,
                l.rapportStock,
                l.rapportSeuil,
                l.rapportManque
              ],
              reapproRows,
            ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => doc.save(),
      name: l.rapportPdfHeading,
    );
  }
}
