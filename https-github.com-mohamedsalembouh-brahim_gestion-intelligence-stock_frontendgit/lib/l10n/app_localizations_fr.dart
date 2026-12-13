// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get language => 'Langue';

  @override
  String get selectLanguage => 'Choisir la langue';

  @override
  String get navPrevisions => 'Prévisions';

  @override
  String get previsionTitle => 'Prévision';

  @override
  String get previsionRiskSubtitle => 'Articles à risque';

  @override
  String get previsionShowButton => 'Voir la prévision';

  @override
  String get noPrevisions => 'Aucune prévision';

  @override
  String get noPrevisionsMessage => 'Aucun article à analyser pour le moment.';

  @override
  String get previsionStockCurrent => 'Stock actuel';

  @override
  String get previsionDaysBeforeRupture => 'Jours avant rupture';

  @override
  String previsionDaysUnit(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
      zero: '0 jour',
    );
    return '$_temp0';
  }

  @override
  String get previsionRiskRupture => 'Rupture';

  @override
  String get previsionRiskImminent => 'Rupture imminente';

  @override
  String get previsionRiskWatch => 'À surveiller';

  @override
  String get previsionRiskOk => 'OK';

  @override
  String get previsionRiskInsufficient => 'Données insuffisantes';

  @override
  String get previsionConsoDaily => 'Conso. moyenne / jour';

  @override
  String get previsionConsoWeekly => 'Conso. moyenne / semaine';

  @override
  String get previsionRuptureDate => 'Date de rupture estimée';

  @override
  String get previsionReapproSuggested => 'Réappro. suggéré';

  @override
  String get previsionReliability => 'Fiabilité';

  @override
  String get previsionReliabilityLow => 'Faible';

  @override
  String get previsionReliabilityMedium => 'Moyenne';

  @override
  String get previsionReliabilityGood => 'Bonne';

  @override
  String get previsionLowReliabilityHint =>
      'Historique insuffisant pour une prévision fiable.';

  @override
  String get previsionConsoHistory => 'Historique de consommation';

  @override
  String get previsionNoHistory =>
      'Pas assez de données pour tracer un graphique.';

  @override
  String previsionWindowDays(int days) {
    return 'Fenêtre d\'analyse : $days jours';
  }

  @override
  String get previsionChartUnitHint => 'Quantité consommée par semaine';

  @override
  String get navRapports => 'Rapports';

  @override
  String get rapportsTitle => 'Rapports';

  @override
  String get rapportsExportPdf => 'Exporter en PDF';

  @override
  String get rapportsExporting => 'Génération du PDF…';

  @override
  String get rapportPeriod => 'Période';

  @override
  String rapportDaysShort(int days) {
    return '$days j';
  }

  @override
  String get rapportEmptyTitle => 'Aucune donnée de rapport';

  @override
  String get rapportEmptyMessage =>
      'Les rapports apparaîtront dès que vous aurez des articles et des mouvements.';

  @override
  String get rapportNoData => 'Pas assez de données pour tracer ce graphique.';

  @override
  String get rapportTotal => 'Total';

  @override
  String get rapportSansCategorie => 'Sans catégorie';

  @override
  String get rapportSectionSynthese => 'Synthèse';

  @override
  String get rapportSectionMouvementsParJour => 'Mouvements par jour';

  @override
  String get rapportSectionRepartitionType => 'Répartition par type';

  @override
  String get rapportSectionTopArticles => 'Top articles';

  @override
  String get rapportSectionValeurCategorie => 'Valeur par catégorie';

  @override
  String get rapportSectionReappro => 'À réapprovisionner';

  @override
  String get rapportKpiArticles => 'Articles';

  @override
  String get rapportKpiValeurStock => 'Valeur du stock';

  @override
  String get rapportKpiAlertesActives => 'Alertes actives';

  @override
  String get rapportKpiSousSeuil => 'Articles sous seuil';

  @override
  String get rapportKpiMouvements30j => 'Mouvements (30 j)';

  @override
  String get rapportKpiEntrepots => 'Entrepôts';

  @override
  String get rapportEntrees => 'Entrées';

  @override
  String get rapportSorties => 'Sorties';

  @override
  String get rapportMouvementsParJourHint =>
      'Entrées et sorties sur la période';

  @override
  String get rapportTopArticlesHint =>
      'Articles les plus sortis sur la période';

  @override
  String get rapportValeurCategorieHint => 'Répartition de la valeur du stock';

  @override
  String get rapportStatusRupture => 'Rupture';

  @override
  String get rapportStatusSousSeuil => 'Sous seuil';

  @override
  String get rapportNoReappro => 'Aucun article sous le seuil mini.';

  @override
  String get rapportStock => 'Stock';

  @override
  String get rapportSeuil => 'Seuil';

  @override
  String get rapportManque => 'Manque';

  @override
  String get rapportPdfHeading => 'Rapport de stock';

  @override
  String get rapportPdfEditionDate => 'Date d\'édition';

  @override
  String get rapportPdfPeriod => 'Période d\'analyse';

  @override
  String get rapportPdfColIndicateur => 'Indicateur';

  @override
  String get rapportPdfColValeur => 'Valeur';

  @override
  String get rapportPdfColArticle => 'Article';

  @override
  String get rapportPdfColCategorie => 'Catégorie';

  @override
  String get rapportPdfColType => 'Type';

  @override
  String get rapportPdfColNombre => 'Nombre';

  @override
  String get rapportPdfColQuantite => 'Quantité';

  @override
  String get rapportPdfColDate => 'Date';

  @override
  String get rapportPdfFooter => 'Généré par Inventiq';

  @override
  String get navDashboard => 'Tableau de bord';

  @override
  String get navDashboardShort => 'Accueil';

  @override
  String get navArticles => 'Articles';

  @override
  String get navMouvements => 'Mouvements de stock';

  @override
  String get navMouvementsShort => 'Mouvements';

  @override
  String get navAlertes => 'Alertes';

  @override
  String get navEntrepots => 'Entrepôts';

  @override
  String get navCategories => 'Catégories';

  @override
  String get navUtilisateurs => 'Utilisateurs';

  @override
  String get navEntreprises => 'Entreprises';

  @override
  String get navPlatformDashboard => 'Tableau de bord plateforme';

  @override
  String get navPlatformDashboardShort => 'Plateforme';

  @override
  String get platformScope => 'Administration plateforme';

  @override
  String get platformOverview => 'Vue d\'ensemble de la plateforme';

  @override
  String get platformManagement => 'Gestion de la plateforme';

  @override
  String get indicatorEntreprises => 'Entreprises';

  @override
  String get indicatorEntreprisesActives => 'Entreprises actives';

  @override
  String get indicatorUtilisateurs => 'Utilisateurs';

  @override
  String get shortcutManageEntreprises => 'Gérer les entreprises';

  @override
  String get shortcutManageEntreprisesSub => 'Créer, activer ou désactiver';

  @override
  String get shortcutManageUsers => 'Gérer les utilisateurs';

  @override
  String get shortcutManageUsersSub => 'Créer des comptes administrateurs';

  @override
  String get sectionConfiguration => 'CONFIGURATION';

  @override
  String get sectionAdministration => 'ADMINISTRATION';

  @override
  String get drawerLogout => 'Se déconnecter';

  @override
  String get appVersion => 'Version 1.0.0';

  @override
  String get defaultUser => 'Utilisateur';

  @override
  String get allEntreprises => 'Toutes les entreprises';

  @override
  String entrepriseNumber(Object id) {
    return 'Entreprise #$id';
  }

  @override
  String get activeEntreprise => 'Entreprise active';

  @override
  String get loginSubtitle => 'Connectez-vous à votre espace';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mot de passe';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get emailRequired => 'Saisissez votre email.';

  @override
  String get emailInvalid => 'Email invalide.';

  @override
  String get passwordRequired => 'Saisissez votre mot de passe.';

  @override
  String get loginErrorInvalidCredentials => 'Email ou mot de passe incorrect.';

  @override
  String get loginErrorEntrepriseDisabled =>
      'Entreprise désactivée. Contactez votre administrateur.';

  @override
  String loginErrorServerUnreachable(String url) {
    return 'Serveur injoignable à $url. Vérifiez le WiFi et l\'\'IP du PC.';
  }

  @override
  String get loginErrorGeneric => 'Échec de la connexion. Réessayez.';

  @override
  String get appTagline => 'Maîtrisez vos stocks, en toute intelligence.';

  @override
  String get refresh => 'Actualiser';

  @override
  String get overview => 'Vue d\'ensemble';

  @override
  String get shortcuts => 'Raccourcis';

  @override
  String get latestAlerts => 'Dernières alertes';

  @override
  String get shortcutNewArticle => 'Nouvel article';

  @override
  String get shortcutNewArticleSub => 'Ajouter un produit au catalogue';

  @override
  String get shortcutNewMouvement => 'Enregistrer un mouvement';

  @override
  String get shortcutNewMouvementSub => 'Entrée ou sortie de stock';

  @override
  String get shortcutCategories => 'Gérer les catégories';

  @override
  String get shortcutCategoriesSub => 'Organiser le catalogue';

  @override
  String get indicatorArticles => 'Articles';

  @override
  String get indicatorAlertsActive => 'Alertes en cours';

  @override
  String get indicatorEntrepots => 'Entrepôts';

  @override
  String get indicatorEstimatedValue => 'Valeur estimée';

  @override
  String get noAlertsHint => 'Aucune alerte. Tout est sous contrôle.';

  @override
  String get alertFallbackTitle => 'Alerte';

  @override
  String get articleFab => 'Article';

  @override
  String get searchArticleHint => 'Rechercher un article…';

  @override
  String get search => 'Rechercher';

  @override
  String get searchMouvementHint => 'Rechercher un mouvement…';

  @override
  String get searchAlerteHint => 'Rechercher une alerte…';

  @override
  String get searchEntrepriseHint => 'Rechercher une entreprise…';

  @override
  String get searchUserHint => 'Rechercher un utilisateur…';

  @override
  String get noResultsGeneric =>
      'Aucun élément ne correspond à votre recherche.';

  @override
  String get phoneExactly8 => 'Le numéro doit contenir exactement 8 chiffres.';

  @override
  String get phoneFormat234 =>
      'Le numéro doit faire 8 chiffres et commencer par 2, 3 ou 4.';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String noResultsMessage(String query) {
    return 'Aucun article ne correspond à « $query ».';
  }

  @override
  String get noArticles => 'Aucun article';

  @override
  String get noArticlesEditable =>
      'Commencez par ajouter votre premier article.';

  @override
  String get noArticlesReadonly => 'Aucun article à afficher.';

  @override
  String get addArticle => 'Ajouter un article';

  @override
  String refPrefix(String ref) {
    return 'Réf. $ref';
  }

  @override
  String get noCategory => 'Sans catégorie';

  @override
  String get stockLow => 'Stock bas';

  @override
  String stockCount(Object count) {
    return 'Stock $count';
  }

  @override
  String get articleDetailTitle => 'Détail article';

  @override
  String get deleteArticleTitle => 'Supprimer l\'article ?';

  @override
  String deleteArticleMessage(String name) {
    return 'Cette action est irréversible.\n« $name » sera supprimé.';
  }

  @override
  String get articleDeleted => 'Article supprimé.';

  @override
  String get noReference => 'Sans référence';

  @override
  String get stockTotal => 'Stock total';

  @override
  String get seuilMinShort => 'Seuil min.';

  @override
  String get stockBelowThreshold => 'Stock au niveau ou sous le seuil minimum.';

  @override
  String get informations => 'Informations';

  @override
  String get fieldCategory => 'Catégorie';

  @override
  String get fieldUnit => 'Unité';

  @override
  String get fieldBarcode => 'Code-barre';

  @override
  String get fieldDescription => 'Description';

  @override
  String get stockByWarehouse => 'Stock par entrepôt';

  @override
  String get noStockForArticle => 'Aucun stock enregistré pour cet article.';

  @override
  String entrepotNumber(Object id) {
    return 'Entrepôt #$id';
  }

  @override
  String get modify => 'Modifier';

  @override
  String get actions => 'Actions';

  @override
  String get activate => 'Activer';

  @override
  String get deactivate => 'Désactiver';

  @override
  String get myProfile => 'Mon profil';

  @override
  String get editMyProfile => 'Modifier mon profil';

  @override
  String get profileUpdated => 'Profil mis à jour';

  @override
  String get delete => 'Supprimer';

  @override
  String get newArticle => 'Nouvel article';

  @override
  String get editArticle => 'Modifier l\'article';

  @override
  String get selectWarehouseForArticle =>
      'Sélectionnez un entrepôt pour l\'article.';

  @override
  String get articleUpdated => 'Article mis à jour.';

  @override
  String get articleCreated => 'Article créé.';

  @override
  String get fieldDesignationRequired => 'Désignation *';

  @override
  String get designationHint => 'Ex. Ciment 50kg';

  @override
  String get designationRequiredError => 'La désignation est obligatoire';

  @override
  String get fieldReference => 'Référence';

  @override
  String get referenceHint => 'Ex. ART-001';

  @override
  String get fieldPrixUnitaire => 'Prix unitaire';

  @override
  String get prixHint => '0.00';

  @override
  String get invalidNumber => 'Nombre invalide';

  @override
  String get mustBePositive => 'Doit être positif';

  @override
  String get seuilHint => '0';

  @override
  String get invalidInteger => 'Entier invalide';

  @override
  String get uniteHint => 'Ex. pièce, kg, litre';

  @override
  String get selectCategorie => 'Sélectionner une catégorie';

  @override
  String get optionNone => 'Aucune';

  @override
  String get fieldEntreprise => 'Entreprise';

  @override
  String get selectEntreprise => 'Sélectionner une entreprise';

  @override
  String get fieldEntrepotRequired => 'Entrepôt *';

  @override
  String get selectEntrepot => 'Sélectionner un entrepôt';

  @override
  String get entrepotRequired => 'Entrepôt obligatoire';

  @override
  String get fieldQuantiteInitiale => 'Quantité initiale';

  @override
  String get codeBarreHint => 'Ex. 6112000123456';

  @override
  String get fieldImageUrl => 'URL de l\'image';

  @override
  String get imageUrlHint => 'https://…';

  @override
  String get descriptionHint => 'Notes, caractéristiques…';

  @override
  String get save => 'Enregistrer';

  @override
  String get create => 'Créer';

  @override
  String get mouvementFab => 'Mouvement';

  @override
  String get noMouvement => 'Aucun mouvement';

  @override
  String get noMouvementMessage =>
      'Enregistrez une première entrée ou sortie de stock.';

  @override
  String get newMouvementButton => 'Nouveau mouvement';

  @override
  String articleNumber(Object id) {
    return 'Article #$id';
  }

  @override
  String get typeEntree => 'Entrée';

  @override
  String get typeSortie => 'Sortie';

  @override
  String get typeTransfert => 'Transfert';

  @override
  String get typeAjustement => 'Ajustement';

  @override
  String get newMouvementTitle => 'Nouveau mouvement';

  @override
  String get selectArticleError => 'Sélectionnez un article.';

  @override
  String get mouvementSaved => 'Mouvement enregistré.';

  @override
  String get typeMouvement => 'Type de mouvement';

  @override
  String get fieldArticleRequired => 'Article *';

  @override
  String get articleRequired => 'Article obligatoire';

  @override
  String get fieldQuantiteRequired => 'Quantité *';

  @override
  String get quantiteRequired => 'La quantité est obligatoire';

  @override
  String get mustBeGreaterThanZero => 'Doit être supérieur à 0';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldMotif => 'Motif';

  @override
  String get motifHint => 'Ex. réception fournisseur, vente…';

  @override
  String get saveMouvement => 'Enregistrer le mouvement';

  @override
  String get selectArticleHint => 'Sélectionner un article';

  @override
  String get fieldEntrepotSource => 'Entrepôt source *';

  @override
  String get fieldEntrepotDestination => 'Entrepôt destination *';

  @override
  String get entrepotDestinationRequired =>
      'Entrepôt de destination obligatoire';

  @override
  String get sourceDestinationSame =>
      'La source et la destination doivent être différentes.';

  @override
  String get fieldQuantiteTransfert => 'Quantité à transférer *';

  @override
  String get fieldQuantiteAjustement =>
      'Nouvelle quantité (valeur réelle constatée) *';

  @override
  String get ajustementHelp =>
      'Saisissez le stock réel constaté : il remplacera la quantité actuelle (ce n\'est pas un ajout ni un retrait).';

  @override
  String get alerteDeleted => 'Alerte supprimée.';

  @override
  String get markAsRead => 'Marquer comme lu';

  @override
  String get alerteMarkedAsRead => 'Alerte marquée comme lue.';

  @override
  String get noAlerte => 'Aucune alerte';

  @override
  String get noAlerteMessage =>
      'Tous les stocks sont au-dessus de leur seuil minimum.';

  @override
  String get statutNonLue => 'Non lue';

  @override
  String get statutLue => 'Lue';

  @override
  String get entrepotFab => 'Entrepôt';

  @override
  String get entrepotDeleted => 'Entrepôt supprimé.';

  @override
  String get noEntrepot => 'Aucun entrepôt';

  @override
  String get noEntrepotMessage => 'Ajoutez un premier lieu de stockage.';

  @override
  String get add => 'Ajouter';

  @override
  String respPrefix(String name) {
    return 'Resp. $name';
  }

  @override
  String get newEntrepot => 'Nouvel entrepôt';

  @override
  String get editEntrepot => 'Modifier l\'entrepôt';

  @override
  String get entrepotUpdated => 'Entrepôt mis à jour.';

  @override
  String get entrepotCreated => 'Entrepôt créé.';

  @override
  String get fieldNomRequired => 'Nom *';

  @override
  String get nomRequired => 'Le nom est obligatoire';

  @override
  String get fieldAdresse => 'Adresse';

  @override
  String get fieldResponsable => 'Responsable';

  @override
  String get selectHint => 'Sélectionner';

  @override
  String get categorieFab => 'Catégorie';

  @override
  String get categorieDeleted => 'Catégorie supprimée.';

  @override
  String get noCategorie => 'Aucune catégorie';

  @override
  String get noCategorieMessage =>
      'Créez une première catégorie pour organiser vos articles.';

  @override
  String get newCategorie => 'Nouvelle catégorie';

  @override
  String get editCategorie => 'Modifier la catégorie';

  @override
  String get categorieUpdated => 'Catégorie mise à jour.';

  @override
  String get categorieCreated => 'Catégorie créée.';

  @override
  String get userFab => 'Utilisateur';

  @override
  String get adminFab => 'Administrateur';

  @override
  String get newAdmin => 'Nouvel administrateur';

  @override
  String get userDeleted => 'Utilisateur supprimé.';

  @override
  String get cannotDeleteUserHistory =>
      'Impossible de supprimer : cet utilisateur a un historique de mouvements ou d\'inventaires.';

  @override
  String get cannotDeleteLastAdmin =>
      'Impossible de supprimer le dernier administrateur de l\'entreprise.';

  @override
  String get noUser => 'Aucun utilisateur';

  @override
  String get noUserMessage => 'Ajoutez un premier utilisateur.';

  @override
  String get inactif => 'Inactif';

  @override
  String get newUser => 'Nouvel utilisateur';

  @override
  String get userCreated => 'Utilisateur créé.';

  @override
  String get fieldNom => 'Nom';

  @override
  String get nomRequiredShort => 'Nom requis.';

  @override
  String get fieldPrenom => 'Prénom';

  @override
  String get emailRequiredShort => 'Email requis.';

  @override
  String get passwordMin => 'Au moins 4 caractères.';

  @override
  String get fieldRole => 'Rôle';

  @override
  String get chooseEntreprise => 'Choisissez une entreprise.';

  @override
  String get roleSuperAdmin => 'Super administrateur';

  @override
  String get roleAdmin => 'Administrateur';

  @override
  String get roleGestionnaire => 'Gestionnaire';

  @override
  String get roleMagasinier => 'Magasinier';

  @override
  String get roleDecideur => 'Décideur';

  @override
  String get entrepriseFab => 'Entreprise';

  @override
  String get noEntreprise => 'Aucune entreprise';

  @override
  String get noEntrepriseMessage => 'Créez une première entreprise.';

  @override
  String get statutActive => 'Active';

  @override
  String get statutInactive => 'Inactive';

  @override
  String get newEntreprise => 'Nouvelle entreprise';

  @override
  String get entrepriseCreated => 'Entreprise créée.';

  @override
  String get entrepriseDeleted => 'Entreprise supprimée.';

  @override
  String get deleteEntreprise => 'Supprimer l\'entreprise';

  @override
  String get deleteEntrepriseTitle => 'Supprimer l\'entreprise ?';

  @override
  String deleteEntrepriseWarning(String name) {
    return 'Cette action est IRRÉVERSIBLE. Toutes les données de « $name » (utilisateurs, produits, mouvements, stocks…) seront définitivement supprimées.';
  }

  @override
  String get deleteEntrepriseConfirmPrompt =>
      'Pour confirmer, tapez le nom exact de l\'entreprise :';

  @override
  String get deleteEntrepriseConfirmHint => 'Nom de l\'entreprise';

  @override
  String get fieldTelephone => 'Téléphone';

  @override
  String get retry => 'Réessayer';

  @override
  String get errorTitle => 'Oups, connexion impossible';

  @override
  String errorUnexpected(Object error) {
    return 'Une erreur inattendue est survenue.\n$error';
  }

  @override
  String get noDataReceived => 'Aucune donnée reçue.';

  @override
  String get genericError => 'Une erreur est survenue.';

  @override
  String get confirmDeleteTitle => 'Supprimer ?';

  @override
  String confirmDeleteMessage(String name) {
    return '« $name » sera définitivement supprimé.';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String apiServerUnreachable(String url) {
    return 'Impossible de joindre le serveur.\n\nCauses possibles :\n• Le backend n\'\'est pas démarré sur le PC.\n• Le téléphone et le PC ne sont pas sur le même WiFi.\n• L\'\'adresse du serveur a changé (IP du PC).\n\nServeur visé : $url';
  }

  @override
  String get apiBadRequest => 'Requête invalide. Vérifiez les champs saisis.';

  @override
  String get apiUnauthorized => 'Accès non autorisé.';

  @override
  String get apiNotFound => 'Ressource introuvable.';

  @override
  String get apiServerError => 'Erreur interne du serveur.';

  @override
  String get navInventaires => 'Inventaires';

  @override
  String get newInventaire => 'Nouvel inventaire';

  @override
  String get noInventaire => 'Aucun inventaire';

  @override
  String get noInventaireMessage =>
      'Démarrez un premier inventaire pour compter votre stock.';

  @override
  String get statutEnCours => 'En cours';

  @override
  String get statutCloture => 'Clôturé';

  @override
  String get startInventaireTitle => 'Démarrer un inventaire';

  @override
  String get selectEntrepotToCount => 'Sélectionnez l\'entrepôt à inventorier';

  @override
  String get inventaireStarted => 'Inventaire démarré.';

  @override
  String get inventaireDetailTitle => 'Comptage d\'inventaire';

  @override
  String get quantiteTheorique => 'Quantité théorique';

  @override
  String get quantitePhysique => 'Quantité physique';

  @override
  String get ecartLabel => 'Écart';

  @override
  String get theoriqueShort => 'Théo.';

  @override
  String get physiqueShort => 'Physique';

  @override
  String get countSaved => 'Comptage enregistré.';

  @override
  String get recapLignes => 'Lignes';

  @override
  String get recapEcarts => 'Écarts';

  @override
  String get scan => 'Scanner';

  @override
  String get scanArticle => 'Scanner un article';

  @override
  String get closeInventaire => 'Clôturer l\'inventaire';

  @override
  String get closeInventaireConfirmTitle => 'Clôturer l\'inventaire ?';

  @override
  String get closeInventaireConfirmMessage =>
      'Les ajustements de stock seront appliqués et l\'inventaire ne pourra plus être modifié.';

  @override
  String get confirm => 'Confirmer';

  @override
  String get inventaireClosed => 'Inventaire clôturé.';

  @override
  String get clotureResumeTitle => 'Résumé de la clôture';

  @override
  String resumeLignesComptees(Object counted, Object total) {
    return 'Lignes comptées : $counted sur $total';
  }

  @override
  String resumeEcartsCount(Object count) {
    return 'Écarts constatés : $count';
  }

  @override
  String resumeAjustementsCount(Object count) {
    return 'Ajustements appliqués : $count';
  }

  @override
  String get readOnlyInventaire => 'Inventaire clôturé — lecture seule.';

  @override
  String get closeDialog => 'Fermer';

  @override
  String get emptyLignes => 'Aucune ligne dans cet inventaire.';

  @override
  String get addArticleToInventaire => 'Ajouter l\'article';

  @override
  String addArticleQuestion(String name) {
    return 'L\'article « $name » n\'est pas dans l\'inventaire. L\'ajouter ?';
  }

  @override
  String get articleAdded => 'Article ajouté à l\'inventaire.';

  @override
  String get enterPhysicalQuantity => 'Saisir la quantité physique';

  @override
  String get scannerTitle => 'Scanner un article';

  @override
  String get scannerHint => 'Placez le code-barres dans le cadre';

  @override
  String get manualEntry => 'Saisie manuelle';

  @override
  String get enterCodeManually => 'Entrer le code';

  @override
  String get cameraPermissionDenied => 'Autorisation caméra refusée';

  @override
  String get cameraPermissionDeniedMessage =>
      'Autorisez l\'accès à la caméra pour scanner, ou utilisez la saisie manuelle.';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get cameraError => 'Impossible d\'ouvrir la caméra.';

  @override
  String get articleNotFound => 'Article introuvable';

  @override
  String articleNotFoundForCode(String code) {
    return 'Aucun article ne correspond au code « $code ».';
  }

  @override
  String get validate => 'Valider';

  @override
  String get toggleTorch => 'Lampe torche';

  @override
  String get showQr => 'Afficher le QR';

  @override
  String get noCodeForQr => 'Aucun code disponible pour générer un QR.';

  @override
  String get exportLabel => 'Exporter';

  @override
  String get printLabel => 'Imprimer';

  @override
  String get editEntreprise => 'Modifier l\'entreprise';

  @override
  String get entrepriseUpdated => 'Entreprise mise à jour.';

  @override
  String get entrepriseActiveToggle => 'Entreprise active';

  @override
  String get editUser => 'Modifier l\'utilisateur';

  @override
  String get userUpdated => 'Utilisateur mis à jour.';

  @override
  String get passwordOptionalHint =>
      'Laisser vide pour conserver le mot de passe actuel';

  @override
  String get filtersTitle => 'Filtres';

  @override
  String get filterReset => 'Réinitialiser';

  @override
  String get filterApply => 'Appliquer';

  @override
  String get filterPeriod => 'Période';

  @override
  String get filterPeriodToday => 'Aujourd\'hui';

  @override
  String get filterPeriod7Days => '7 jours';

  @override
  String get filterPeriod30Days => '30 jours';

  @override
  String get filterPeriodAll => 'Tout';

  @override
  String get filterPeriodCustom => 'Personnalisé';

  @override
  String get filterChooseDateRange => 'Choisir une plage de dates';

  @override
  String get filterArticle => 'Article';

  @override
  String get filterArticleAll => 'Tous les articles';

  @override
  String get filterEntrepot => 'Entrepôt';

  @override
  String get filterEntrepotAll => 'Tous les entrepôts';

  @override
  String get filterCategoryAll => 'Toutes les catégories';

  @override
  String get filterStockStatus => 'Statut du stock';

  @override
  String get filterStockStatusAll => 'Tous';

  @override
  String get filterStockStatusOk => 'Stock OK';
}
