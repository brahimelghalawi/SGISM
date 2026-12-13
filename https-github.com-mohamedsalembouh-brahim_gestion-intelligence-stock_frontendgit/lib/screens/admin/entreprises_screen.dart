import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../l10n/app_localizations.dart';
import '../../models/entreprise.dart';
import '../../services/entreprise_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/async_view.dart';
import '../../widgets/bottom_sheet_form.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';

/// Gestion des entreprises (tenants) — réservé au SUPER_ADMIN.
class EntreprisesScreen extends StatefulWidget {
  /// Focalise la barre de recherche à l'ouverture (depuis le bouton loupe du
  /// tableau de bord plateforme).
  final bool autofocusSearch;
  const EntreprisesScreen({super.key, this.autofocusSearch = false});

  @override
  State<EntreprisesScreen> createState() => _EntreprisesScreenState();
}

class _EntreprisesScreenState extends State<EntreprisesScreen> {
  late Future<List<Entreprise>> _future;
  // Liste tenue en état : permet une mise à jour EN PLACE après (dés)activation
  // (le badge change immédiatement, sans re-fetch ni écran de chargement).
  List<Entreprise> _items = [];
  String _query = '';
  int? _togglingId;
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _future = _load();
    if (widget.autofocusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  Future<List<Entreprise>> _load() async {
    final data = await context.read<EntrepriseService>().getAll();
    _items = data;
    return data;
  }

  /// (Dés)active une entreprise via l'endpoint DÉDIÉ (PATCH /activer|/desactiver),
  /// indépendant du formulaire d'édition (donc non bloqué par la validation du
  /// téléphone). Met à jour l'objet dans l'état + setState -> le badge et le
  /// détail reflètent le changement IMMÉDIATEMENT, sans quitter l'écran.
  Future<void> _toggleActive(Entreprise e) async {
    final id = e.id;
    if (id == null || _togglingId != null) return;
    final active = (e.statut ?? 'ACTIVE') == 'ACTIVE';
    setState(() => _togglingId = id);
    final l = AppLocalizations.of(context);
    try {
      final updated =
          await context.read<EntrepriseService>().setActive(id, !active);
      if (!mounted) return;
      setState(() {
        final i = _items.indexWhere((x) => x.id == id);
        if (i >= 0) _items[i] = updated;
        _togglingId = null;
      });
      AppSnackbar.success(context, l.entrepriseUpdated);
    } catch (err) {
      if (!mounted) return;
      setState(() => _togglingId = null);
      AppSnackbar.error(context, err);
    }
  }

  List<Entreprise> _filter(List<Entreprise> list) {
    if (_query.trim().isEmpty) return list;
    final q = _query.toLowerCase();
    return list.where((e) {
      final fields = <String?>[e.nom, e.adresse, e.telephone, e.email];
      return fields.any((f) => f != null && f.toLowerCase().contains(q));
    }).toList();
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  Future<void> _openForm({Entreprise? entreprise}) async {
    final saved = await showModalBottomSheet<Entreprise>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EntrepriseForm(entreprise: entreprise),
    );
    if (saved == null || !mounted) return;
    // Mise à jour EN PLACE (même pattern que la (dés)activation) : la nouvelle
    // entreprise (création) apparaît IMMÉDIATEMENT en tête de liste, ou
    // l'entreprise éditée est remplacée — sans re-fetch ni écran de chargement.
    // On réaligne [_future] sur [_items] pour rester cohérent avec l'AsyncView.
    setState(() {
      final i = _items.indexWhere((x) => x.id == saved.id);
      if (i >= 0) {
        _items[i] = saved;
      } else {
        _items.insert(0, saved);
      }
      // SynchronousFuture : l'AsyncView se reconstruit IMMÉDIATEMENT avec la
      // nouvelle liste (pas de frame de chargement), tout en gardant la logique
      // « liste vide -> EmptyState » cohérente avec [_items].
      _future = SynchronousFuture(List<Entreprise>.from(_items));
    });
  }

  /// Suppression DÉFINITIVE d'une entreprise, précédée d'une confirmation FORTE
  /// (l'utilisateur doit retaper le nom exact). Après succès : retrait immédiat
  /// de la liste. Les compteurs du tableau de bord se mettent à jour au retour
  /// (mécanisme de refresh existant : RouteObserver / _push).
  Future<void> _delete(Entreprise e) async {
    final id = e.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteEntrepriseDialog(name: e.nom),
    );
    if (confirmed != true || !mounted) return;
    final l = AppLocalizations.of(context);
    try {
      await context.read<EntrepriseService>().delete(id);
      if (!mounted) return;
      setState(() {
        _items.removeWhere((x) => x.id == id);
        // SynchronousFuture : l'AsyncView se reconstruit IMMÉDIATEMENT avec la
      // nouvelle liste (pas de frame de chargement), tout en gardant la logique
      // « liste vide -> EmptyState » cohérente avec [_items].
      _future = SynchronousFuture(List<Entreprise>.from(_items));
      });
      AppSnackbar.success(context, l.entrepriseDeleted);
    } catch (err) {
      if (!mounted) return;
      AppSnackbar.error(context, err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.navEntreprises)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_entreprise',
        onPressed: _openForm,
        icon: const Icon(Icons.add_business_rounded),
        label: Text(l.entrepriseFab),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: TextField(
              focusNode: _searchFocus,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l.searchEntrepriseHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _refresh,
              child: AsyncView<List<Entreprise>>(
                future: _future,
                onRetry: _refresh,
                isEmpty: (d) => d.isEmpty,
                emptyView: _empty(),
                // On rend depuis l'état [_items] (et non la donnée du Future) pour
                // refléter instantanément une (dés)activation faite en place.
                builder: (context, _) {
                  final filtered = _filter(_items);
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
                    itemBuilder: (context, i) => _EntrepriseCard(
                      entreprise: filtered[i],
                      onTap: () => _openForm(entreprise: filtered[i]),
                      onToggleActive: () => _toggleActive(filtered[i]),
                      onDelete: () => _delete(filtered[i]),
                      toggling: _togglingId == filtered[i].id,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() => LayoutBuilder(
        builder: (context, _) {
          final l = AppLocalizations.of(context);
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: EmptyState(
                  icon: Icons.business_outlined,
                  title: l.noEntreprise,
                  message: l.noEntrepriseMessage,
                ),
              ),
            ],
          );
        },
      );
}

class _EntrepriseCard extends StatelessWidget {
  final Entreprise entreprise;
  final VoidCallback onTap;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;
  final bool toggling;
  const _EntrepriseCard({
    required this.entreprise,
    required this.onTap,
    required this.onToggleActive,
    required this.onDelete,
    required this.toggling,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final active = (entreprise.statut ?? 'ACTIVE') == 'ACTIVE';
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.sm, AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.level1,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.info.withValues(alpha: 0.12),
                child:
                    const Icon(Icons.business_rounded, color: AppColors.info),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entreprise.nom, style: textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(entreprise.adresse ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              StatusBadge(
                label: active ? l.statutActive : l.statutInactive,
                color: active ? AppColors.success : AppColors.textSecondary,
              ),
              // Menu d'actions : (dés)activation immédiate + modification.
              toggling
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.sm),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.primary),
                      ),
                    )
                  : PopupMenuButton<String>(
                      tooltip: l.actions,
                      icon: const Icon(Icons.more_vert_rounded,
                          color: AppColors.textSecondary),
                      onSelected: (v) {
                        if (v == 'toggle') {
                          onToggleActive();
                        } else if (v == 'edit') {
                          onTap();
                        } else if (v == 'delete') {
                          onDelete();
                        }
                      },
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(children: [
                            const Icon(Icons.edit_rounded, size: 20),
                            const SizedBox(width: AppSpacing.sm),
                            Text(l.modify),
                          ]),
                        ),
                        PopupMenuItem(
                          value: 'toggle',
                          child: Row(children: [
                            Icon(
                                active
                                    ? Icons.toggle_off_rounded
                                    : Icons.toggle_on_rounded,
                                size: 20,
                                color: active
                                    ? AppColors.textSecondary
                                    : AppColors.success),
                            const SizedBox(width: AppSpacing.sm),
                            Text(active ? l.deactivate : l.activate),
                          ]),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(children: [
                            const Icon(Icons.delete_outline_rounded,
                                size: 20, color: AppColors.error),
                            const SizedBox(width: AppSpacing.sm),
                            Text(l.deleteEntreprise,
                                style:
                                    const TextStyle(color: AppColors.error)),
                          ]),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntrepriseForm extends StatefulWidget {
  /// Entreprise à modifier (null => création).
  final Entreprise? entreprise;
  const _EntrepriseForm({this.entreprise});

  bool get isEdit => entreprise != null;

  @override
  State<_EntrepriseForm> createState() => _EntrepriseFormState();
}

class _EntrepriseFormState extends State<_EntrepriseForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _adresse;
  late final TextEditingController _telephone;
  late final TextEditingController _email;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.entreprise;
    _nom = TextEditingController(text: e?.nom ?? '');
    _adresse = TextEditingController(text: e?.adresse ?? '');
    _telephone = TextEditingController(text: e?.telephone ?? '');
    _email = TextEditingController(text: e?.email ?? '');
  }

  @override
  void dispose() {
    _nom.dispose();
    _adresse.dispose();
    _telephone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final l = AppLocalizations.of(context);
    try {
      final entreprise = Entreprise(
        id: widget.entreprise?.id,
        nom: _nom.text.trim(),
        adresse: _adresse.text.trim(),
        telephone: _telephone.text.trim(),
        email: _email.text.trim(),
        // Statut préservé : la (dés)activation se fait via le menu de la carte
        // (endpoint dédié). Le mapper backend ignore les nulls, donc le statut
        // n'est jamais écrasé par une simple édition d'infos.
        statut: widget.entreprise?.statut,
      );
      final service = context.read<EntrepriseService>();
      // On renvoie l'entreprise enregistrée (créée ou mise à jour) afin que la
      // liste l'insère/remplace EN PLACE et l'affiche immédiatement.
      final Entreprise saved = widget.isEdit
          ? await service.update(widget.entreprise!.id!, entreprise)
          : await service.create(entreprise);
      if (!mounted) return;
      AppSnackbar.success(
          context, widget.isEdit ? l.entrepriseUpdated : l.entrepriseCreated);
      Navigator.pop(context, saved);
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
      title: widget.isEdit ? l.editEntreprise : l.newEntreprise,
      formKey: _formKey,
      saving: _saving,
      isEdit: widget.isEdit,
      onSave: _save,
      fields: [
        TextFormField(
          controller: _nom,
          decoration: InputDecoration(labelText: l.fieldNom),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? l.nomRequiredShort : null,
        ),
        TextFormField(
          controller: _adresse,
          decoration: InputDecoration(labelText: l.fieldAdresse),
        ),
        TextFormField(
          controller: _telephone,
          keyboardType: TextInputType.number,
          // Clavier numérique + au plus 8 chiffres saisissables (impossible d'en
          // taper davantage). La validation impose EXACTEMENT 8 chiffres.
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8),
          ],
          maxLength: 8,
          decoration: InputDecoration(labelText: l.fieldTelephone),
          validator: (v) {
            final value = (v ?? '').trim();
            // 8 chiffres ET premier chiffre ∈ {2,3,4} (numéros valides en Mauritanie).
            return RegExp(r'^[234][0-9]{7}$').hasMatch(value)
                ? null
                : l.phoneFormat234;
          },
        ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: l.email),
        ),
      ],
    );
  }
}

/// Dialogue de confirmation FORTE de suppression d'une entreprise.
///
/// L'action étant IRRÉVERSIBLE (suppression de toutes les données associées),
/// l'utilisateur doit retaper le nom EXACT de l'entreprise : le bouton de
/// suppression (rouge) reste désactivé tant que la saisie ne correspond pas.
class _DeleteEntrepriseDialog extends StatefulWidget {
  final String name;
  const _DeleteEntrepriseDialog({required this.name});

  @override
  State<_DeleteEntrepriseDialog> createState() =>
      _DeleteEntrepriseDialogState();
}

class _DeleteEntrepriseDialogState extends State<_DeleteEntrepriseDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final matches = _controller.text.trim() == widget.name.trim();
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(l.deleteEntrepriseTitle)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.deleteEntrepriseWarning(widget.name),
              style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Text(l.deleteEntrepriseConfirmPrompt,
              style: textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _controller,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l.deleteEntrepriseConfirmHint,
              prefixIcon: const Icon(Icons.business_rounded),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.cancel),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            disabledBackgroundColor:
                AppColors.error.withValues(alpha: 0.35),
          ),
          onPressed: matches ? () => Navigator.pop(context, true) : null,
          icon: const Icon(Icons.delete_forever_rounded),
          label: Text(l.delete),
        ),
      ],
    );
  }
}
