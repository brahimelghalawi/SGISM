import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../l10n/app_localizations.dart';
import '../../models/entrepot.dart';
import '../../services/entrepot_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/async_view.dart';
import '../../widgets/bottom_sheet_form.dart';
import '../../widgets/empty_state.dart';

/// Liste + CRUD des entrepôts.
class EntrepotsScreen extends StatefulWidget {
  const EntrepotsScreen({super.key});

  @override
  State<EntrepotsScreen> createState() => _EntrepotsScreenState();
}

class _EntrepotsScreenState extends State<EntrepotsScreen> {
  late Future<List<Entrepot>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Entrepot>> _load() =>
      context.read<EntrepotService>().getAll();

  Future<void> _refresh() async {
    final f = _load();
    setState(() {
      _future = f;
    });
    await f;
  }

  Future<void> _openForm({Entrepot? entrepot}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EntrepotForm(entrepot: entrepot),
    );
    if (saved == true) _refresh();
  }

  Future<void> _delete(Entrepot e) async {
    final ok = await confirmDelete(context, e.nom);
    if (ok != true) return;
    if (!mounted) return;
    try {
      await context.read<EntrepotService>().delete(e.id!);
      if (!mounted) return;
      AppSnackbar.success(context, AppLocalizations.of(context).entrepotDeleted);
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
      appBar: AppBar(title: Text(l.navEntrepots)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_entrepot',
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.entrepotFab),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: AsyncView<List<Entrepot>>(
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
              final e = list[i];
              return _card(
                l: l,
                icon: Icons.warehouse_rounded,
                title: e.nom,
                subtitle: [
                  if (e.adresse != null && e.adresse!.isNotEmpty) e.adresse!,
                  if (e.responsable != null && e.responsable!.isNotEmpty)
                    l.respPrefix(e.responsable!),
                ].join('  •  '),
                onEdit: () => _openForm(entrepot: e),
                onDelete: () => _delete(e),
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
            icon: Icons.warehouse_outlined,
            title: l.noEntrepot,
            message: l.noEntrepotMessage,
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

  Widget _card({
    required AppLocalizations l,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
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
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadii.iconBadge),
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text(l.modify)),
              PopupMenuItem(value: 'delete', child: Text(l.delete)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EntrepotForm extends StatefulWidget {
  final Entrepot? entrepot;
  const _EntrepotForm({this.entrepot});

  @override
  State<_EntrepotForm> createState() => _EntrepotFormState();
}

class _EntrepotFormState extends State<_EntrepotForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _adresse;
  late final TextEditingController _responsable;
  bool _saving = false;

  bool get _isEdit => widget.entrepot != null;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.entrepot?.nom ?? '');
    _adresse = TextEditingController(text: widget.entrepot?.adresse ?? '');
    _responsable =
        TextEditingController(text: widget.entrepot?.responsable ?? '');
  }

  @override
  void dispose() {
    _nom.dispose();
    _adresse.dispose();
    _responsable.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final entrepot = Entrepot(
      id: widget.entrepot?.id,
      nom: _nom.text.trim(),
      adresse: _adresse.text.trim().isEmpty ? null : _adresse.text.trim(),
      responsable:
          _responsable.text.trim().isEmpty ? null : _responsable.text.trim(),
      // L'entreprise n'est plus saisie : à la création le backend l'assigne depuis
      // le token (contexte) ; en édition elle est immuable (le backend l'ignore).
      // On conserve la valeur existante pour ne rien casser côté modèle.
      entrepriseId: widget.entrepot?.entrepriseId,
    );
    try {
      final service = context.read<EntrepotService>();
      if (_isEdit) {
        await service.update(entrepot.id!, entrepot);
      } else {
        await service.create(entrepot);
      }
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      AppSnackbar.success(
          context, _isEdit ? l.entrepotUpdated : l.entrepotCreated);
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
      title: _isEdit ? l.editEntrepot : l.newEntrepot,
      formKey: _formKey,
      saving: _saving,
      onSave: _save,
      isEdit: _isEdit,
      fields: [
        _field(l.fieldNomRequired, _nom,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? l.nomRequired : null),
        _field(l.fieldAdresse, _adresse),
        _field(l.fieldResponsable, _responsable),
      ],
    );
  }

  Widget _field(String label, TextEditingController c,
      {String? Function(String?)? validator}) {
    return TextFormField(
      controller: c,
      validator: validator,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: label),
    );
  }
}
