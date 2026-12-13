import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../l10n/app_localizations.dart';
import '../../models/categorie.dart';
import '../../services/categorie_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/async_view.dart';
import '../../widgets/bottom_sheet_form.dart';
import '../../widgets/empty_state.dart';

/// Liste + CRUD des catégories.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<Categorie>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Categorie>> _load() =>
      context.read<CategorieService>().getAll();

  Future<void> _refresh() async {
    final f = _load();
    setState(() {
      _future = f;
    });
    await f;
  }

  Future<void> _openForm({Categorie? categorie}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategorieForm(categorie: categorie),
    );
    if (saved == true) _refresh();
  }

  Future<void> _delete(Categorie c) async {
    final ok = await confirmDelete(context, c.nom);
    if (ok != true) return;
    if (!mounted) return;
    try {
      await context.read<CategorieService>().delete(c.id!);
      if (!mounted) return;
      AppSnackbar.success(
          context, AppLocalizations.of(context).categorieDeleted);
      _refresh();
    } catch (err) {
      if (!mounted) return;
      AppSnackbar.error(context, err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.navCategories)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_categorie',
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.categorieFab),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: AsyncView<List<Categorie>>(
          future: _future,
          onRetry: _refresh,
          isEmpty: (d) => d.isEmpty,
          emptyView: _empty(),
          builder: (context, list) => ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) {
              final c = list[i];
              final textTheme = Theme.of(context).textTheme;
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
                        color: AppColors.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadii.iconBadge),
                      ),
                      child: const Icon(Icons.category_rounded,
                          color: AppColors.accent, size: 24),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.nom, style: textTheme.titleSmall),
                          if (c.description != null &&
                              c.description!.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(c.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall),
                          ],
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (v) =>
                          v == 'edit' ? _openForm(categorie: c) : _delete(c),
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'edit', child: Text(l.modify)),
                        PopupMenuItem(
                            value: 'delete', child: Text(l.delete)),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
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
            icon: Icons.category_outlined,
            title: l.noCategorie,
            message: l.noCategorieMessage,
            action: ElevatedButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_rounded),
              label: Text(l.add),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategorieForm extends StatefulWidget {
  final Categorie? categorie;
  const _CategorieForm({this.categorie});

  @override
  State<_CategorieForm> createState() => _CategorieFormState();
}

class _CategorieFormState extends State<_CategorieForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _description;
  bool _saving = false;

  bool get _isEdit => widget.categorie != null;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.categorie?.nom ?? '');
    _description =
        TextEditingController(text: widget.categorie?.description ?? '');
  }

  @override
  void dispose() {
    _nom.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final categorie = Categorie(
      id: widget.categorie?.id,
      nom: _nom.text.trim(),
      description:
          _description.text.trim().isEmpty ? null : _description.text.trim(),
      parentId: widget.categorie?.parentId,
      // L'entreprise n'est plus saisie : à la création le backend l'assigne depuis
      // le token (contexte) ; en édition elle est immuable (le backend l'ignore).
      // On conserve la valeur existante pour ne rien casser côté modèle.
      entrepriseId: widget.categorie?.entrepriseId,
    );
    try {
      final service = context.read<CategorieService>();
      if (_isEdit) {
        await service.update(categorie.id!, categorie);
      } else {
        await service.create(categorie);
      }
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      AppSnackbar.success(
          context, _isEdit ? l.categorieUpdated : l.categorieCreated);
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BottomSheetForm(
      title: _isEdit ? l.editCategorie : l.newCategorie,
      formKey: _formKey,
      saving: _saving,
      isEdit: _isEdit,
      onSave: _save,
      fields: [
        TextFormField(
          controller: _nom,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l.fieldNomRequired),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? l.nomRequired : null,
        ),
        TextFormField(
          controller: _description,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l.fieldDescription),
        ),
      ],
    );
  }
}
