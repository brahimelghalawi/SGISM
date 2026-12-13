import 'package:flutter/widgets.dart';

/// Observateur de routes PARTAGÉ, branché sur `MaterialApp.navigatorObservers`.
///
/// Permet à un écran de la coquille (monté dans un `IndexedStack`) de réagir
/// quand une route empilée PAR-DESSUS lui est dépilée — typiquement le retour
/// d'un écran de gestion ouvert depuis le drawer (root navigator), cas que le
/// `TabRefreshMixin` (changement d'onglet) ne couvre pas.
///
/// Un écran s'y abonne via `routeObserver.subscribe(this, ModalRoute.of(context))`
/// en implémentant [RouteAware] : son `didPopNext()` est alors invoqué au retour,
/// ce qui déclenche le rechargement (ex. compteur du tableau de bord plateforme).
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();
