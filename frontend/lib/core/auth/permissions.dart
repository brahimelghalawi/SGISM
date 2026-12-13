import '../../models/utilisateur.dart' show Role;

/// Règles d'accès centralisées par rôle (matrice métier de l'application).
///
/// Permet de masquer/afficher les entrées de menu et les boutons d'action
/// de façon maintenable, sans dupliquer les `if (role == ...)` dans les écrans.
///
/// Matrice :
/// - SUPER_ADMIN  : administrateur de la PLATEFORME uniquement. Gestion des entreprises,
///   gestion des comptes utilisateurs et tableau de bord plateforme (stats globales).
///   Il ne voit AUCUNE donnée métier d'une entreprise (articles, mouvements, stocks,
///   alertes, inventaires, catégories, entrepôts).
/// - ADMIN        : tout (son entreprise) + gestion des utilisateurs de son entreprise.
/// - GESTIONNAIRE : articles, mouvements, entrepôts, catégories, alertes (pas d'utilisateurs).
/// - MAGASINIER   : mouvements, alertes, consultation articles/stock (lecture, pas de CRUD articles).
/// - DECIDEUR     : tableau de bord, alertes — LECTURE seule (aucun bouton créer/modifier/supprimer).
class Permissions {
  final Role role;
  const Permissions(this.role);

  bool get isSuperAdmin => role == Role.superAdmin;
  bool get isAdmin => role == Role.admin;
  bool get isGestionnaire => role == Role.gestionnaire;
  bool get isMagasinier => role == Role.magasinier;
  bool get isDecideur => role == Role.decideur;

  /// Le décideur est en lecture seule sur tout.
  bool get readOnly => role == Role.decideur;

  // ---- Visibilité des sections (menu / navigation) ----

  /// Tableau de bord MÉTIER : tous les rôles métier. Masqué au SUPER_ADMIN
  /// (administrateur plateforme, il n'a pas de données métier).
  bool get canViewDashboard => !isSuperAdmin;

  /// Tableau de bord PLATEFORME (stats globales agrégées) : SUPER_ADMIN uniquement.
  bool get canViewPlatformDashboard => isSuperAdmin;

  bool get canViewArticles => isAdmin || isGestionnaire || isMagasinier;

  bool get canViewMouvements => isAdmin || isGestionnaire || isMagasinier;

  /// Alertes : tous les rôles métier, y compris décideur (lecture). Pas le SUPER_ADMIN.
  bool get canViewAlertes => !isSuperAdmin;

  /// Prévisions (« articles à risque ») : analyse décisionnelle de consommation
  /// et de rupture. Tous les rôles métier — le DÉCIDEUR en est le premier
  /// destinataire ; le magasinier y trouve aussi un appui au réappro. Pas le
  /// SUPER_ADMIN (aucune donnée métier).
  bool get canViewPrevisions =>
      isAdmin || isGestionnaire || isMagasinier || isDecideur;

  /// Rapports & graphiques décisionnels (synthèse, mouvements, valeur du stock,
  /// réappro) : ADMIN, GESTIONNAIRE et surtout le DÉCIDEUR (premier destinataire
  /// de l'analyse). Pas le MAGASINIER (terrain) ni le SUPER_ADMIN (plateforme).
  bool get canViewRapports => isAdmin || isGestionnaire || isDecideur;

  /// Inventaires (comptage physique terrain) : ADMIN, GESTIONNAIRE, MAGASINIER
  /// (le magasinier fait les inventaires terrain). Masqué au DECIDEUR et au SUPER_ADMIN.
  bool get canViewInventaires => isAdmin || isGestionnaire || isMagasinier;

  bool get canViewEntrepots => isAdmin || isGestionnaire;

  bool get canViewCategories => isAdmin || isGestionnaire;

  /// Gestion des utilisateurs : SUPER_ADMIN (plateforme) et ADMIN (sa propre entreprise).
  bool get canManageUsers => isSuperAdmin || isAdmin;

  /// Gestion des entreprises (tenants) : SUPER_ADMIN uniquement.
  bool get canManageEntreprises => isSuperAdmin;

  // ---- Actions d'écriture (créer / modifier / supprimer) ----

  bool get canEditArticles => isAdmin || isGestionnaire;

  bool get canEditMouvements =>
      isAdmin || isGestionnaire || isMagasinier;

  /// Réaliser un inventaire (démarrer, saisir, clôturer) : mêmes rôles que la vue,
  /// le décideur restant en lecture seule.
  bool get canEditInventaires =>
      isAdmin || isGestionnaire || isMagasinier;

  bool get canEditEntrepots => isAdmin || isGestionnaire;

  bool get canEditCategories => isAdmin || isGestionnaire;
}
