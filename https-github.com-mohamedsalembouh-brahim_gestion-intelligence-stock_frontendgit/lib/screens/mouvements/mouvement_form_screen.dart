import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../models/entrepot.dart';
import '../../models/mouvement_stock.dart';
import '../../services/article_service.dart';
import '../../services/entrepot_service.dart';
import '../../services/mouvement_service.dart';
import '../../widgets/app_snackbar.dart';

/// Formulaire d'enregistrement d'un mouvement de stock (entrée / sortie…).
class MouvementFormScreen extends StatefulWidget {
  const MouvementFormScreen({super.key});

  @override
  State<MouvementFormScreen> createState() => _MouvementFormScreenState();
}

class _MouvementFormScreenState extends State<MouvementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantite = TextEditingController();
  final _motif = TextEditingController();

  TypeMouvement _type = TypeMouvement.entree;
  int? _articleId;
  int? _entrepotId;
  int? _entrepotDestinationId;
  DateTime _date = DateTime.now();

  bool get _isTransfert => _type == TypeMouvement.transfert;
  bool get _isAjustement => _type == TypeMouvement.ajustement;

  List<Article> _articles = [];
  List<Entrepot> _entrepots = [];
  bool _loadingRefs = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadRefs();
  }

  Future<void> _loadRefs() async {
    try {
      final articleService = context.read<ArticleService>();
      final entrepotService = context.read<EntrepotService>();
      final articles = await articleService.getAll();
      final entrepots = await entrepotService.getAll();
      if (!mounted) return;
      setState(() {
        _articles = articles;
        _entrepots = entrepots;
        _articleId = articles.isNotEmpty ? articles.first.id : null;
        _entrepotId = entrepots.isNotEmpty ? entrepots.first.id : null;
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
    _quantite.dispose();
    _motif.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _date = DateTime(
          picked.year, picked.month, picked.day, _date.hour, _date.minute));
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    if (_articleId == null) {
      AppSnackbar.error(context, l.selectArticleError);
      return;
    }
    setState(() => _saving = true);

    final entrepriseId = _articles
        .firstWhere((a) => a.id == _articleId,
            orElse: () => Article(designation: ''))
        .entrepriseId;

    final mouvement = MouvementStock(
      type: _type,
      quantite: int.tryParse(_quantite.text.trim()) ?? 0,
      dateMouvement: _date,
      motif: _motif.text.trim().isEmpty ? null : _motif.text.trim(),
      articleId: _articleId,
      entrepotId: _entrepotId,
      // Destination envoyée uniquement pour un TRANSFERT.
      entrepotDestinationId: _isTransfert ? _entrepotDestinationId : null,
      entrepriseId: entrepriseId,
    );

    try {
      await context.read<MouvementService>().create(mouvement);
      if (!mounted) return;
      AppSnackbar.success(context, l.mouvementSaved);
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
      appBar: AppBar(title: Text(l.newMouvementTitle)),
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
                    // Marge basse + barre système : le bouton d'enregistrement
                    // reste visible/cliquable sur tous les appareils.
                    AppSpacing.xxl + MediaQuery.viewPaddingOf(context).bottom),
                children: [
                  _label(l.typeMouvement),
                  _TypeSelector(
                    value: _type,
                    onChanged: (t) => setState(() {
                      _type = t;
                      // La destination n'a de sens que pour un TRANSFERT.
                      if (t != TypeMouvement.transfert) {
                        _entrepotDestinationId = null;
                      }
                    }),
                  ),
                  _gap(),
                  _label(l.fieldArticleRequired),
                  DropdownButtonFormField<int?>(
                    initialValue: _articleId,
                    isExpanded: true,
                    decoration:
                        InputDecoration(hintText: l.selectArticleHint),
                    items: _articles
                        .map((a) => DropdownMenuItem<int?>(
                              value: a.id,
                              child: Text(a.designation,
                                  overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _articleId = v),
                    validator: (v) =>
                        v == null ? l.articleRequired : null,
                  ),
                  _gap(),
                  // Entrepôt « source » (ou simplement « Entrepôt » hors transfert).
                  _label(_isTransfert
                      ? l.fieldEntrepotSource
                      : l.fieldEntrepotRequired),
                  DropdownButtonFormField<int?>(
                    initialValue: _entrepotId,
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
                    onChanged: (v) => setState(() {
                      _entrepotId = v;
                      // Un transfert ne peut pas avoir source = destination :
                      // si la destination devient égale à la nouvelle source, on la réinitialise.
                      if (_entrepotDestinationId == v) {
                        _entrepotDestinationId = null;
                      }
                    }),
                    validator: (v) => v == null ? l.entrepotRequired : null,
                  ),
                  // Entrepôt de destination : uniquement pour un TRANSFERT.
                  if (_isTransfert) ...[
                    _gap(),
                    _label(l.fieldEntrepotDestination),
                    DropdownButtonFormField<int?>(
                      initialValue: _entrepotDestinationId,
                      isExpanded: true,
                      decoration:
                          InputDecoration(hintText: l.selectEntrepot),
                      // L'entrepôt source n'est PAS proposé comme destination
                      // (impossible de transférer un entrepôt vers lui-même).
                      items: _entrepots
                          .where((e) => e.id != _entrepotId)
                          .map((e) => DropdownMenuItem<int?>(
                                value: e.id,
                                child: Text(e.nom,
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _entrepotDestinationId = v),
                      validator: (v) {
                        if (v == null) return l.entrepotDestinationRequired;
                        if (v == _entrepotId) return l.sourceDestinationSame;
                        return null;
                      },
                    ),
                  ],
                  _gap(),
                  // Libellé de quantité adapté au type : à transférer, nouvelle
                  // quantité réelle (ajustement) ou quantité simple.
                  _label(_isTransfert
                      ? l.fieldQuantiteTransfert
                      : _isAjustement
                          ? l.fieldQuantiteAjustement
                          : l.fieldQuantiteRequired),
                  TextFormField(
                    controller: _quantite,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      hintText: l.seuilHint,
                      // Précise que l'ajustement fixe la valeur absolue du stock.
                      helperText: _isAjustement ? l.ajustementHelp : null,
                      helperMaxLines: 3,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l.quantiteRequired;
                      }
                      final n = int.tryParse(v.trim());
                      if (n == null) return l.invalidNumber;
                      // AJUSTEMENT : valeur absolue >= 0 ; sinon strictement > 0.
                      if (_isAjustement) {
                        if (n < 0) return l.mustBeGreaterThanZero;
                      } else if (n <= 0) {
                        return l.mustBeGreaterThanZero;
                      }
                      return null;
                    },
                  ),
                  _gap(),
                  _label(l.fieldDate),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(AppRadii.button),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.calendar_today_rounded),
                      ),
                      child: Text(Formatters.date(_date)),
                    ),
                  ),
                  _gap(),
                  _label(l.fieldMotif),
                  TextFormField(
                    controller: _motif,
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(hintText: l.motifHint),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.check_rounded),
                    label: Text(l.saveMouvement),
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

class _TypeSelector extends StatelessWidget {
  final TypeMouvement value;
  final ValueChanged<TypeMouvement> onChanged;

  const _TypeSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: TypeMouvement.values.map((t) {
        final selected = t == value;
        return ChoiceChip(
          label: Text(typeMouvementLabel(l, t)),
          selected: selected,
          onSelected: (_) => onChanged(t),
          showCheckmark: false,
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.surfaceMuted,
          labelStyle: textTheme.bodyMedium?.copyWith(
            color: selected ? Colors.white : AppColors.textTitle,
            fontWeight: FontWeight.w600,
          ),
        );
      }).toList(),
    );
  }
}
