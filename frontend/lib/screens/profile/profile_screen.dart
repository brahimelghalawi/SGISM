import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_snackbar.dart';

/// « Mon profil » : permet à l'utilisateur CONNECTÉ (tous rôles) de modifier ses
/// propres informations (nom, prénom, email) et de changer son mot de passe.
/// Le rôle et l'entreprise sont affichés en lecture seule (non modifiables).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _prenom;
  late final TextEditingController _email;
  final _password = TextEditingController();
  bool _obscurePassword = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nom = TextEditingController(text: user?.nom ?? '');
    _prenom = TextEditingController(text: user?.prenom ?? '');
    _email = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nom.dispose();
    _prenom.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final l = AppLocalizations.of(context);
    try {
      final pwd = _password.text.trim();
      await context.read<AuthProvider>().updateProfile(
            nom: _nom.text.trim(),
            prenom: _prenom.text.trim(),
            email: _email.text.trim(),
            motDePasse: pwd.isEmpty ? null : _password.text,
          );
      if (!mounted) return;
      AppSnackbar.success(context, l.profileUpdated);
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final roleText = user == null ? '' : roleLabel(l, user.role);
    final entrepriseText = auth.permissions.isSuperAdmin
        ? l.platformScope
        : (user?.entrepriseNom ?? '—');

    return Scaffold(
      appBar: AppBar(title: Text(l.myProfile)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
          children: [
            TextFormField(
              controller: _nom,
              decoration: InputDecoration(labelText: l.fieldNom),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l.nomRequiredShort : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _prenom,
              decoration: InputDecoration(labelText: l.fieldPrenom),
            ),
            const SizedBox(height: AppSpacing.md),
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
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _password,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: l.password,
                helperText: l.passwordOptionalHint,
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: (v) {
                // Champ vide = mot de passe inchangé.
                if (v == null || v.isEmpty) return null;
                return v.length < 4 ? l.passwordMin : null;
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            // Rôle et entreprise : lecture seule (non modifiables par l'utilisateur).
            _readOnlyTile(context, Icons.badge_rounded, l.fieldRole, roleText),
            const SizedBox(height: AppSpacing.md),
            _readOnlyTile(
                context, Icons.business_rounded, l.fieldEntreprise, entrepriseText),
            const SizedBox(height: AppSpacing.xxl),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readOnlyTile(
      BuildContext context, IconData icon, String label, String value) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '—' : value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
