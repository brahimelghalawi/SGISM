import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/entreprise.dart';
import '../../models/utilisateur.dart';
import '../../providers/auth_provider.dart';
import '../../services/entreprise_service.dart';
import '../../services/utilisateur_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/async_view.dart';
import '../../widgets/bottom_sheet_form.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';

/// Gestion des utilisateurs (SUPER_ADMIN : uniquement les ADMIN ; ADMIN : sa propre entreprise).
class UsersScreen extends StatefulWidget {
  /// Focalise la barre de recherche à l'ouverture (bouton loupe plateforme).
  final bool autofocusSearch;
  const UsersScreen({super.key, this.autofocusSearch = false});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  late Future<List<Utilisateur>> _future;
  // Liste tenue en mémoire : permet une mise à jour EN PLACE immédiate après
  // création / édition / suppression (pas de re-fetch ni d'écran de chargement).
  List<Utilisateur> _items = [];
  String _query = '';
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

  Future<List<Utilisateur>> _load() async {
    final data = await context.read<UtilisateurService>().getAll();
    _items = data;
    return data;
  }

  List<Utilisateur> _filter(List<Utilisateur> list, AppLocalizations l) {
    if (_query.trim().isEmpty) return list;
    final q = _query.toLowerCase();
    return list.where((u) {
      final fields = <String?>[
        u.nomComplet,
        u.email,
        roleLabel(l, u.role),
      ];
      return fields.any((f) => f != null && f.toLowerCase().contains(q));
    }).toList();
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  Future<void> _openForm({Utilisateur? user}) async {
    final saved = await showModalBottomSheet<Utilisateur>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UserForm(user: user),
    );
    if (saved == null || !mounted) return;
    // Mise à jour EN PLACE : le nouvel utilisateur (création) apparaît
    // IMMÉDIATEMENT en tête, ou l'utilisateur édité est remplacé — sans re-fetch.
    setState(() {
      final i = _items.indexWhere((x) => x.id == saved.id);
      if (i >= 0) {
        _items[i] = saved;
      } else {
        _items.insert(0, saved);
      }
      _future = SynchronousFuture(List<Utilisateur>.from(_items));
    });
  }

  Future<void> _delete(Utilisateur u) async {
    final ok = await confirmDelete(context, u.nomComplet);
    if (ok != true || !mounted) return;
    try {
      await context.read<UtilisateurService>().delete(u.id!);
      if (!mounted) return;
      // Succès : retrait IMMÉDIAT de la liste en place.
      setState(() {
        _items.removeWhere((x) => x.id == u.id);
        _future = SynchronousFuture(List<Utilisateur>.from(_items));
      });
      AppSnackbar.success(context, AppLocalizations.of(context).userDeleted);
    } catch (e) {
      // Échec (ex. utilisateur avec historique) : message MÉTIER clair, liste inchangée.
      if (!mounted) return;
      AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Le SUPER_ADMIN ne crée que des comptes ADMIN : le bouton l'indique clairement.
    final isSuperAdmin = context.watch<AuthProvider>().permissions.isSuperAdmin;
    return Scaffold(
      appBar: AppBar(title: Text(l.navUtilisateurs)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_user',
        onPressed: _openForm,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(isSuperAdmin ? l.adminFab : l.userFab),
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
                hintText: l.searchUserHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _refresh,
              child: AsyncView<List<Utilisateur>>(
                future: _future,
                onRetry: _refresh,
                isEmpty: (d) => d.isEmpty,
                emptyView: _empty(),
                // On rend depuis l'état [_items] (et non la donnée du Future) pour
                // refléter instantanément une création/édition/suppression en place.
                builder: (context, _) {
                  final filtered = _filter(_items, l);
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
                    itemBuilder: (context, i) => _UserCard(
                      user: filtered[i],
                      onTap: () => _openForm(user: filtered[i]),
                      onDelete: () => _delete(filtered[i]),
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
                  icon: Icons.group_outlined,
                  title: l.noUser,
                  message: l.noUserMessage,
                ),
              ),
            ],
          );
        },
      );
}

class _UserCard extends StatelessWidget {
  final Utilisateur user;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _UserCard(
      {required this.user, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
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
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary.withValues(alpha: 0.10),
                child:
                    const Icon(Icons.person_rounded, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.nomComplet, style: textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(user.email ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        StatusBadge(
                          label: roleLabel(l, user.role),
                          color: AppColors.primary,
                          icon: Icons.badge_rounded,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        if (!user.actif)
                          StatusBadge(
                            label: l.inactif,
                            color: AppColors.textSecondary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.delete,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.error),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Formulaire de création / édition d'utilisateur.
class _UserForm extends StatefulWidget {
  /// Utilisateur à modifier (null => création).
  final Utilisateur? user;
  const _UserForm({this.user});

  bool get isEdit => user != null;

  @override
  State<_UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<_UserForm> {
  final _formKey = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _prenom = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  Role _role = Role.magasinier;
  int? _entrepriseId;
  bool _saving = false;
  bool _obscurePassword = true;

  late Future<List<Entreprise>> _entreprises;

  @override
  void initState() {
    super.initState();
    _entreprises = context.read<EntrepriseService>().getAll();
    final auth = context.read<AuthProvider>();
    final u = widget.user;
    if (u != null) {
      // Édition : préremplissage depuis l'utilisateur existant.
      _nom.text = u.nom;
      _prenom.text = u.prenom ?? '';
      _email.text = u.email ?? '';
      _role = u.role;
      _entrepriseId = u.entrepriseId;
    } else if (auth.permissions.isSuperAdmin) {
      // Création par le SUPER_ADMIN : uniquement des comptes ADMIN.
      _role = Role.admin;
    }
    // Pour un ADMIN, l'entreprise est toujours imposée (la sienne).
    if (!auth.permissions.isSuperAdmin) {
      _entrepriseId = auth.user?.entrepriseId;
    }
  }

  @override
  void dispose() {
    _nom.dispose();
    _prenom.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  List<Role> _assignableRoles(bool isSuperAdmin) {
    // Le SUPER_ADMIN (administrateur plateforme) ne crée QUE des comptes ADMIN.
    final roles = isSuperAdmin
        ? <Role>[Role.admin]
        // Un ADMIN crée les rôles métier de son entreprise (mais pas de SUPER_ADMIN).
        : Role.values.where((r) => r != Role.superAdmin).toList();
    // En édition, garantir que le rôle courant figure dans la liste (sinon le
    // Dropdown aurait une valeur initiale hors de ses items).
    if (widget.isEdit && !roles.contains(_role)) roles.add(_role);
    return roles;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final l = AppLocalizations.of(context);
    try {
      final user = Utilisateur(
        id: widget.user?.id,
        nom: _nom.text.trim(),
        prenom: _prenom.text.trim(),
        email: _email.text.trim(),
        role: _role,
        actif: widget.user?.actif ?? true,
        entrepriseId: _role == Role.superAdmin ? null : _entrepriseId,
      );
      final service = context.read<UtilisateurService>();
      // On renvoie l'utilisateur enregistré pour une insertion/remplacement EN PLACE.
      final Utilisateur saved;
      if (widget.isEdit) {
        // Mot de passe optionnel en édition (laisser vide = inchangé).
        final pwd = _password.text.trim();
        saved = await service.update(widget.user!.id!, user,
            motDePasse: pwd.isEmpty ? null : _password.text);
      } else {
        saved = await service.create(user, _password.text);
      }
      if (!mounted) return;
      AppSnackbar.success(context, widget.isEdit ? l.userUpdated : l.userCreated);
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
    final isSuperAdmin = context.read<AuthProvider>().permissions.isSuperAdmin;

    return BottomSheetForm(
      // Création par le SUPER_ADMIN = nouvel ADMIN : le titre l'indique.
      title: widget.isEdit
          ? l.editUser
          : (isSuperAdmin ? l.newAdmin : l.newUser),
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
          controller: _prenom,
          decoration: InputDecoration(labelText: l.fieldPrenom),
        ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: l.email),
          validator: (v) {
            final value = v?.trim() ?? '';
            if (value.isEmpty) return l.emailRequiredShort;
            if (!value.contains('@')) return l.emailInvalid;
            return null;
          },
        ),
        TextFormField(
          controller: _password,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: l.password,
            helperText: widget.isEdit ? l.passwordOptionalHint : null,
            // Icône œil : afficher/masquer le mot de passe saisi (utile à
            // l'éditeur autorisé pour vérifier le nouveau mot de passe).
            suffixIcon: IconButton(
              icon: Icon(_obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          validator: (v) {
            // En édition, un champ vide signifie "ne pas changer".
            if (widget.isEdit && (v == null || v.isEmpty)) return null;
            return (v == null || v.length < 4) ? l.passwordMin : null;
          },
        ),
        // Sélecteur de rôle : inutile pour le SUPER_ADMIN (qui ne crée que des
        // ADMIN, rôle forcé). Affiché uniquement pour l'ADMIN, qui choisit le
        // rôle métier du compte de son entreprise.
        if (!isSuperAdmin)
          DropdownButtonFormField<Role>(
            initialValue: _role,
            decoration: InputDecoration(labelText: l.fieldRole),
            items: [
              for (final r in _assignableRoles(isSuperAdmin))
                DropdownMenuItem(value: r, child: Text(roleLabel(l, r))),
            ],
            onChanged: (v) => setState(() => _role = v ?? Role.magasinier),
          ),
        if (isSuperAdmin && _role != Role.superAdmin)
          FutureBuilder<List<Entreprise>>(
            future: _entreprises,
            builder: (context, snapshot) {
              final list = snapshot.data ?? const <Entreprise>[];
              return DropdownButtonFormField<int?>(
                initialValue: _entrepriseId,
                decoration: InputDecoration(labelText: l.fieldEntreprise),
                items: [
                  for (final e in list)
                    DropdownMenuItem(value: e.id, child: Text(e.nom)),
                ],
                onChanged: (v) => setState(() => _entrepriseId = v),
                validator: (v) =>
                    v == null ? l.chooseEntreprise : null,
              );
            },
          ),
      ],
    );
  }
}
