import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'shell_controller.dart';

/// Rafraîchit AUTOMATIQUEMENT les données d'un onglet quand l'utilisateur y
/// revient.
///
/// Les pages de la barre de navigation vivent dans un [IndexedStack]
/// (cf. `HomeShell`) : elles restent montées en arrière-plan, donc [initState]
/// ne se rejoue PAS au changement d'onglet et les écrans conservent leur
/// ancienne donnée en mémoire. Ce mixin réécoute le [ShellController] et
/// déclenche un re-fetch UNE seule fois, au moment précis où l'onglet
/// (re)devient l'onglet courant — de sorte que toute mutation effectuée
/// ailleurs (enregistrement d'un mouvement, saisie d'inventaire, alerte lue…)
/// soit reflétée sans intervention manuelle.
///
/// L'écran qui l'utilise expose la section qu'il représente ([tabSection]) et
/// le rechargement à exécuter ([refreshOnReturn], typiquement sa méthode
/// `_refresh`). Aucun appel n'est déclenché au premier affichage (l'écran a
/// déjà chargé ses données dans `initState`) ni quand on quitte l'onglet.
mixin TabRefreshMixin<T extends StatefulWidget> on State<T> {
  ShellController? _shell;
  bool _wasCurrent = false;

  /// Section représentée par cet écran dans la navigation principale.
  AppSection get tabSection;

  /// Rechargement déclenché au retour sur l'onglet.
  Future<void> refreshOnReturn();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shell = context.read<ShellController>();
    if (!identical(shell, _shell)) {
      _shell?.removeListener(_onShellChanged);
      _shell = shell;
      _shell!.addListener(_onShellChanged);
      _wasCurrent = shell.current == tabSection;
    }
  }

  void _onShellChanged() {
    final isCurrent = _shell!.current == tabSection;
    // Transition « onglet inactif » -> « onglet courant » : on revient dessus,
    // on recharge. Les autres transitions (on quitte, ou rebuild sans
    // changement) ne déclenchent rien => pas de double appel ni de boucle.
    if (isCurrent && !_wasCurrent && mounted) {
      refreshOnReturn();
    }
    _wasCurrent = isCurrent;
  }

  @override
  void dispose() {
    _shell?.removeListener(_onShellChanged);
    super.dispose();
  }
}
