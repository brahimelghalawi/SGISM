import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../models/categorie.dart';
import '../../models/entrepot.dart';
import '../../providers/auth_provider.dart';
import '../../services/article_service.dart';
import '../../services/categorie_service.dart';
import '../../services/entrepot_service.dart';
import '../../widgets/app_snackbar.dart';

/// Formulaire d'ajout / édition d'un article avec validation des champs.
class ArticleFormScreen extends StatefulWidget {
  final Article? article;
  const ArticleFormScreen({super.key, this.article});

  bool get isEdit => article != null;

  @override
  State<ArticleFormScreen> createState() => _ArticleFormScreenState();
}

class _ArticleFormScreenState extends State<ArticleFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _reference;
  late final TextEditingController _designation;
  late final TextEditingController _description;
  late final TextEditingController _unite;
  late final TextEditingController _prix;
  late final TextEditingController _codeBarre;
  late final TextEditingController _seuil;
  late final TextEditingController _imageUrl;
  late final TextEditingController _quantiteInitiale;

  int? _categorieId;
  int? _entrepriseId;
  int? _entrepotId;

  List<Categorie> _categories = [];
  List<Entrepot> _entrepots = [];
  bool _loadingRefs = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final a = widget.article;
    _reference = TextEditingController(text: a?.reference ?? '');
    _designation = TextEditingController(text: a?.designation ?? '');
    _description = TextEditingController(text: a?.description ?? '');
    _unite = TextEditingController(text: a?.unite ?? '');
    _prix = TextEditingController(
        text: a != null ? a.prixUnitaire.toString() : '');
    _codeBarre = TextEditingController(text: a?.codeBarre ?? '');
    _seuil = TextEditingController(text: a != null ? a.seuilMin.toString() : '0');
    _imageUrl = TextEditingController(text: a?.imageUrl ?? '');
    _quantiteInitiale = TextEditingController(text: '0');
    _categorieId = a?.categorieId;
    // L'entreprise n'est plus saisie : elle est toujours celle de l'utilisateur
    // connecté (et forcée par le contexte backend). On la conserve pour la
    // renvoyer telle quelle (en édition : celle de l'article).
    _entrepriseId = a?.entrepriseId ??
        context.read<AuthProvider>().user?.entrepriseId;
    _loadRefs();
  }

  Future<void> _loadRefs() async {
    try {
      final categorieService = context.read<CategorieService>();
      final entrepotService = context.read<EntrepotService>();
      final cats = await categorieService.getAll();
      final depots = await entrepotService.getAll();
      if (!mounted) return;
      setState(() {
        _categories = cats;
        _entrepots = depots;
        // Entrepôt par défaut (création) : le premier disponible.
        _entrepotId = depots.isNotEmpty ? depots.first.id : null;
        _loadingRefs = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingRefs = false);
      AppSnackbar.error(context, e);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _reference,
      _designation,
      _description,
      _unite,
      _prix,
      _codeBarre,
      _seuil,
      _imageUrl,
      _quantiteInitiale,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    // À la création, l'article doit être rattaché à un entrepôt.
    if (!widget.isEdit && _entrepotId == null) {
      AppSnackbar.error(context, l.selectWarehouseForArticle);
      return;
    }
    setState(() => _saving = true);

    final article = Article(
      id: widget.article?.id,
      reference: _reference.text.trim().isEmpty ? null : _reference.text.trim(),
      designation: _designation.text.trim(),
      description:
          _description.text.trim().isEmpty ? null : _description.text.trim(),
      unite: _unite.text.trim().isEmpty ? null : _unite.text.trim(),
      prixUnitaire: double.tryParse(_prix.text.replaceAll(',', '.')) ?? 0,
      codeBarre:
          _codeBarre.text.trim().isEmpty ? null : _codeBarre.text.trim(),
      seuilMin: int.tryParse(_seuil.text.trim()) ?? 0,
      imageUrl: _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
      categorieId: _categorieId,
      entrepriseId: _entrepriseId,
      // Rattachement entrepôt + stock initial (création uniquement).
      entrepotId: widget.isEdit ? null : _entrepotId,
      quantiteInitiale:
          widget.isEdit ? 0 : (int.tryParse(_quantiteInitiale.text.trim()) ?? 0),
    );

    try {
      final service = context.read<ArticleService>();
      if (widget.isEdit) {
        await service.update(article.id!, article);
      } else {
        await service.create(article);
      }
      if (!mounted) return;
      AppSnackbar.success(
          context, widget.isEdit ? l.articleUpdated : l.articleCreated);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? l.editArticle : l.newArticle),
      ),
      body: _loadingRefs
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    // Marge basse + barre système : bouton d'enregistrement
                    // jamais coupé sous la barre de navigation.
                    AppSpacing.xxl + MediaQuery.viewPaddingOf(context).bottom),
                children: [
                  _label(l.fieldDesignationRequired),
                  TextFormField(
                    controller: _designation,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(hintText: l.designationHint),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l.designationRequiredError
                        : null,
                  ),
                  _gap(),
                  _label(l.fieldReference),
                  TextFormField(
                    controller: _reference,
                    decoration: InputDecoration(hintText: l.referenceHint),
                  ),
                  _gap(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(l.fieldPrixUnitaire),
                            TextFormField(
                              controller: _prix,
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9.,]')),
                              ],
                              decoration:
                                  InputDecoration(hintText: l.prixHint),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return null;
                                final parsed =
                                    double.tryParse(v.replaceAll(',', '.'));
                                if (parsed == null) return l.invalidNumber;
                                if (parsed < 0) return l.mustBePositive;
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(l.seuilMinShort),
                            TextFormField(
                              controller: _seuil,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration:
                                  InputDecoration(hintText: l.seuilHint),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return null;
                                if (int.tryParse(v.trim()) == null) {
                                  return l.invalidInteger;
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  _gap(),
                  _label(l.fieldUnit),
                  TextFormField(
                    controller: _unite,
                    decoration: InputDecoration(hintText: l.uniteHint),
                  ),
                  _gap(),
                  _label(l.fieldCategory),
                  DropdownButtonFormField<int?>(
                    initialValue: _categories.any((c) => c.id == _categorieId)
                        ? _categorieId
                        : null,
                    decoration:
                        InputDecoration(hintText: l.selectCategorie),
                    items: [
                      DropdownMenuItem<int?>(
                          value: null, child: Text(l.optionNone)),
                      ..._categories.map((c) => DropdownMenuItem<int?>(
                            value: c.id,
                            child: Text(c.nom),
                          )),
                    ],
                    onChanged: (v) => setState(() => _categorieId = v),
                  ),
                  if (!widget.isEdit) ...[
                    _gap(),
                    _label(l.fieldEntrepotRequired),
                    DropdownButtonFormField<int?>(
                      initialValue:
                          _entrepots.any((e) => e.id == _entrepotId)
                              ? _entrepotId
                              : null,
                      isExpanded: true,
                      decoration:
                          InputDecoration(hintText: l.selectEntrepot),
                      items: _entrepots
                          .map((e) => DropdownMenuItem<int?>(
                                value: e.id,
                                child: Text(e.nom,
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _entrepotId = v),
                      validator: (v) =>
                          v == null ? l.entrepotRequired : null,
                    ),
                    _gap(),
                    _label(l.fieldQuantiteInitiale),
                    TextFormField(
                      controller: _quantiteInitiale,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(hintText: l.seuilHint),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        if (int.tryParse(v.trim()) == null) {
                          return l.invalidInteger;
                        }
                        return null;
                      },
                    ),
                  ],
                  _gap(),
                  _label(l.fieldBarcode),
                  TextFormField(
                    controller: _codeBarre,
                    decoration: InputDecoration(hintText: l.codeBarreHint),
                  ),
                  _gap(),
                  _label(l.fieldImageUrl),
                  TextFormField(
                    controller: _imageUrl,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(hintText: l.imageUrlHint),
                  ),
                  _gap(),
                  _label(l.fieldDescription),
                  TextFormField(
                    controller: _description,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(hintText: l.descriptionHint),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(widget.isEdit ? l.save : l.create),
                  ),
                ],
              ),
            ),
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

  Widget _gap() => const SizedBox(height: AppSpacing.lg);
}
