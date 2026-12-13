// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Choose language';

  @override
  String get navPrevisions => 'Forecasts';

  @override
  String get previsionTitle => 'Forecast';

  @override
  String get previsionRiskSubtitle => 'Items at risk';

  @override
  String get previsionShowButton => 'View forecast';

  @override
  String get noPrevisions => 'No forecast';

  @override
  String get noPrevisionsMessage => 'No item to analyse yet.';

  @override
  String get previsionStockCurrent => 'Current stock';

  @override
  String get previsionDaysBeforeRupture => 'Days before stockout';

  @override
  String previsionDaysUnit(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: '0 days',
    );
    return '$_temp0';
  }

  @override
  String get previsionRiskRupture => 'Out of stock';

  @override
  String get previsionRiskImminent => 'Imminent stockout';

  @override
  String get previsionRiskWatch => 'To watch';

  @override
  String get previsionRiskOk => 'OK';

  @override
  String get previsionRiskInsufficient => 'Insufficient data';

  @override
  String get previsionConsoDaily => 'Avg. use / day';

  @override
  String get previsionConsoWeekly => 'Avg. use / week';

  @override
  String get previsionRuptureDate => 'Estimated stockout date';

  @override
  String get previsionReapproSuggested => 'Suggested reorder';

  @override
  String get previsionReliability => 'Reliability';

  @override
  String get previsionReliabilityLow => 'Low';

  @override
  String get previsionReliabilityMedium => 'Medium';

  @override
  String get previsionReliabilityGood => 'Good';

  @override
  String get previsionLowReliabilityHint =>
      'Not enough history for a reliable forecast.';

  @override
  String get previsionConsoHistory => 'Consumption history';

  @override
  String get previsionNoHistory => 'Not enough data to draw a chart.';

  @override
  String previsionWindowDays(int days) {
    return 'Analysis window: $days days';
  }

  @override
  String get previsionChartUnitHint => 'Quantity used per week';

  @override
  String get navRapports => 'Reports';

  @override
  String get rapportsTitle => 'Reports';

  @override
  String get rapportsExportPdf => 'Export to PDF';

  @override
  String get rapportsExporting => 'Generating PDF…';

  @override
  String get rapportPeriod => 'Period';

  @override
  String rapportDaysShort(int days) {
    return '$days d';
  }

  @override
  String get rapportEmptyTitle => 'No report data';

  @override
  String get rapportEmptyMessage =>
      'Reports will appear once you have articles and movements.';

  @override
  String get rapportNoData => 'Not enough data to draw this chart.';

  @override
  String get rapportTotal => 'Total';

  @override
  String get rapportSansCategorie => 'Uncategorized';

  @override
  String get rapportSectionSynthese => 'Summary';

  @override
  String get rapportSectionMouvementsParJour => 'Movements per day';

  @override
  String get rapportSectionRepartitionType => 'Breakdown by type';

  @override
  String get rapportSectionTopArticles => 'Top articles';

  @override
  String get rapportSectionValeurCategorie => 'Value by category';

  @override
  String get rapportSectionReappro => 'To reorder';

  @override
  String get rapportKpiArticles => 'Articles';

  @override
  String get rapportKpiValeurStock => 'Stock value';

  @override
  String get rapportKpiAlertesActives => 'Active alerts';

  @override
  String get rapportKpiSousSeuil => 'Below threshold';

  @override
  String get rapportKpiMouvements30j => 'Movements (30 d)';

  @override
  String get rapportKpiEntrepots => 'Warehouses';

  @override
  String get rapportEntrees => 'Inbound';

  @override
  String get rapportSorties => 'Outbound';

  @override
  String get rapportMouvementsParJourHint =>
      'Inbound and outbound over the period';

  @override
  String get rapportTopArticlesHint => 'Most issued articles over the period';

  @override
  String get rapportValeurCategorieHint => 'Stock value breakdown';

  @override
  String get rapportStatusRupture => 'Out of stock';

  @override
  String get rapportStatusSousSeuil => 'Below threshold';

  @override
  String get rapportNoReappro => 'No article below the minimum threshold.';

  @override
  String get rapportStock => 'Stock';

  @override
  String get rapportSeuil => 'Threshold';

  @override
  String get rapportManque => 'Shortfall';

  @override
  String get rapportPdfHeading => 'Stock report';

  @override
  String get rapportPdfEditionDate => 'Issue date';

  @override
  String get rapportPdfPeriod => 'Analysis period';

  @override
  String get rapportPdfColIndicateur => 'Indicator';

  @override
  String get rapportPdfColValeur => 'Value';

  @override
  String get rapportPdfColArticle => 'Article';

  @override
  String get rapportPdfColCategorie => 'Category';

  @override
  String get rapportPdfColType => 'Type';

  @override
  String get rapportPdfColNombre => 'Count';

  @override
  String get rapportPdfColQuantite => 'Quantity';

  @override
  String get rapportPdfColDate => 'Date';

  @override
  String get rapportPdfFooter => 'Generated by Inventiq';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navDashboardShort => 'Home';

  @override
  String get navArticles => 'Items';

  @override
  String get navMouvements => 'Stock movements';

  @override
  String get navMouvementsShort => 'Movements';

  @override
  String get navAlertes => 'Alerts';

  @override
  String get navEntrepots => 'Warehouses';

  @override
  String get navCategories => 'Categories';

  @override
  String get navUtilisateurs => 'Users';

  @override
  String get navEntreprises => 'Companies';

  @override
  String get navPlatformDashboard => 'Platform dashboard';

  @override
  String get navPlatformDashboardShort => 'Platform';

  @override
  String get platformScope => 'Platform administration';

  @override
  String get platformOverview => 'Platform overview';

  @override
  String get platformManagement => 'Platform management';

  @override
  String get indicatorEntreprises => 'Companies';

  @override
  String get indicatorEntreprisesActives => 'Active companies';

  @override
  String get indicatorUtilisateurs => 'Users';

  @override
  String get shortcutManageEntreprises => 'Manage companies';

  @override
  String get shortcutManageEntreprisesSub => 'Create, activate or deactivate';

  @override
  String get shortcutManageUsers => 'Manage users';

  @override
  String get shortcutManageUsersSub => 'Create administrator accounts';

  @override
  String get sectionConfiguration => 'CONFIGURATION';

  @override
  String get sectionAdministration => 'ADMINISTRATION';

  @override
  String get drawerLogout => 'Log out';

  @override
  String get appVersion => 'Version 1.0.0';

  @override
  String get defaultUser => 'User';

  @override
  String get allEntreprises => 'All companies';

  @override
  String entrepriseNumber(Object id) {
    return 'Company #$id';
  }

  @override
  String get activeEntreprise => 'Active company';

  @override
  String get loginSubtitle => 'Sign in to your workspace';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get emailRequired => 'Enter your email.';

  @override
  String get emailInvalid => 'Invalid email.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get loginErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get loginErrorEntrepriseDisabled =>
      'Company deactivated. Please contact your administrator.';

  @override
  String loginErrorServerUnreachable(String url) {
    return 'Server unreachable at $url. Check the WiFi and the PC IP.';
  }

  @override
  String get loginErrorGeneric => 'Sign-in failed. Please try again.';

  @override
  String get appTagline => 'Smart inventory, under control.';

  @override
  String get refresh => 'Refresh';

  @override
  String get overview => 'Overview';

  @override
  String get shortcuts => 'Shortcuts';

  @override
  String get latestAlerts => 'Latest alerts';

  @override
  String get shortcutNewArticle => 'New item';

  @override
  String get shortcutNewArticleSub => 'Add a product to the catalog';

  @override
  String get shortcutNewMouvement => 'Record a movement';

  @override
  String get shortcutNewMouvementSub => 'Stock in or out';

  @override
  String get shortcutCategories => 'Manage categories';

  @override
  String get shortcutCategoriesSub => 'Organize the catalog';

  @override
  String get indicatorArticles => 'Items';

  @override
  String get indicatorAlertsActive => 'Active alerts';

  @override
  String get indicatorEntrepots => 'Warehouses';

  @override
  String get indicatorEstimatedValue => 'Estimated value';

  @override
  String get noAlertsHint => 'No alerts. Everything is under control.';

  @override
  String get alertFallbackTitle => 'Alert';

  @override
  String get articleFab => 'Item';

  @override
  String get searchArticleHint => 'Search for an item…';

  @override
  String get search => 'Search';

  @override
  String get searchMouvementHint => 'Search for a movement…';

  @override
  String get searchAlerteHint => 'Search for an alert…';

  @override
  String get searchEntrepriseHint => 'Search for a company…';

  @override
  String get searchUserHint => 'Search for a user…';

  @override
  String get noResultsGeneric => 'No item matches your search.';

  @override
  String get phoneExactly8 => 'The number must contain exactly 8 digits.';

  @override
  String get phoneFormat234 =>
      'The number must be 8 digits and start with 2, 3 or 4.';

  @override
  String get noResults => 'No results';

  @override
  String noResultsMessage(String query) {
    return 'No item matches “$query”.';
  }

  @override
  String get noArticles => 'No items';

  @override
  String get noArticlesEditable => 'Start by adding your first item.';

  @override
  String get noArticlesReadonly => 'No items to display.';

  @override
  String get addArticle => 'Add an item';

  @override
  String refPrefix(String ref) {
    return 'Ref. $ref';
  }

  @override
  String get noCategory => 'No category';

  @override
  String get stockLow => 'Low stock';

  @override
  String stockCount(Object count) {
    return 'Stock $count';
  }

  @override
  String get articleDetailTitle => 'Item details';

  @override
  String get deleteArticleTitle => 'Delete item?';

  @override
  String deleteArticleMessage(String name) {
    return 'This action cannot be undone.\n“$name” will be deleted.';
  }

  @override
  String get articleDeleted => 'Item deleted.';

  @override
  String get noReference => 'No reference';

  @override
  String get stockTotal => 'Total stock';

  @override
  String get seuilMinShort => 'Min. threshold';

  @override
  String get stockBelowThreshold => 'Stock at or below the minimum threshold.';

  @override
  String get informations => 'Information';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldUnit => 'Unit';

  @override
  String get fieldBarcode => 'Barcode';

  @override
  String get fieldDescription => 'Description';

  @override
  String get stockByWarehouse => 'Stock by warehouse';

  @override
  String get noStockForArticle => 'No stock recorded for this item.';

  @override
  String entrepotNumber(Object id) {
    return 'Warehouse #$id';
  }

  @override
  String get modify => 'Edit';

  @override
  String get actions => 'Actions';

  @override
  String get activate => 'Activate';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get myProfile => 'My profile';

  @override
  String get editMyProfile => 'Edit my profile';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String get delete => 'Delete';

  @override
  String get newArticle => 'New item';

  @override
  String get editArticle => 'Edit item';

  @override
  String get selectWarehouseForArticle => 'Select a warehouse for the item.';

  @override
  String get articleUpdated => 'Item updated.';

  @override
  String get articleCreated => 'Item created.';

  @override
  String get fieldDesignationRequired => 'Name *';

  @override
  String get designationHint => 'e.g. Cement 50kg';

  @override
  String get designationRequiredError => 'Name is required';

  @override
  String get fieldReference => 'Reference';

  @override
  String get referenceHint => 'e.g. ART-001';

  @override
  String get fieldPrixUnitaire => 'Unit price';

  @override
  String get prixHint => '0.00';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String get mustBePositive => 'Must be positive';

  @override
  String get seuilHint => '0';

  @override
  String get invalidInteger => 'Invalid integer';

  @override
  String get uniteHint => 'e.g. piece, kg, liter';

  @override
  String get selectCategorie => 'Select a category';

  @override
  String get optionNone => 'None';

  @override
  String get fieldEntreprise => 'Company';

  @override
  String get selectEntreprise => 'Select a company';

  @override
  String get fieldEntrepotRequired => 'Warehouse *';

  @override
  String get selectEntrepot => 'Select a warehouse';

  @override
  String get entrepotRequired => 'Warehouse is required';

  @override
  String get fieldQuantiteInitiale => 'Initial quantity';

  @override
  String get codeBarreHint => 'e.g. 6112000123456';

  @override
  String get fieldImageUrl => 'Image URL';

  @override
  String get imageUrlHint => 'https://…';

  @override
  String get descriptionHint => 'Notes, characteristics…';

  @override
  String get save => 'Save';

  @override
  String get create => 'Create';

  @override
  String get mouvementFab => 'Movement';

  @override
  String get noMouvement => 'No movements';

  @override
  String get noMouvementMessage => 'Record a first stock entry or exit.';

  @override
  String get newMouvementButton => 'New movement';

  @override
  String articleNumber(Object id) {
    return 'Item #$id';
  }

  @override
  String get typeEntree => 'Stock in';

  @override
  String get typeSortie => 'Stock out';

  @override
  String get typeTransfert => 'Transfer';

  @override
  String get typeAjustement => 'Adjustment';

  @override
  String get newMouvementTitle => 'New movement';

  @override
  String get selectArticleError => 'Select an item.';

  @override
  String get mouvementSaved => 'Movement recorded.';

  @override
  String get typeMouvement => 'Movement type';

  @override
  String get fieldArticleRequired => 'Item *';

  @override
  String get articleRequired => 'Item is required';

  @override
  String get fieldQuantiteRequired => 'Quantity *';

  @override
  String get quantiteRequired => 'Quantity is required';

  @override
  String get mustBeGreaterThanZero => 'Must be greater than 0';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldMotif => 'Reason';

  @override
  String get motifHint => 'e.g. supplier delivery, sale…';

  @override
  String get saveMouvement => 'Save movement';

  @override
  String get selectArticleHint => 'Select an item';

  @override
  String get fieldEntrepotSource => 'Source warehouse *';

  @override
  String get fieldEntrepotDestination => 'Destination warehouse *';

  @override
  String get entrepotDestinationRequired => 'Destination warehouse is required';

  @override
  String get sourceDestinationSame =>
      'Source and destination must be different.';

  @override
  String get fieldQuantiteTransfert => 'Quantity to transfer *';

  @override
  String get fieldQuantiteAjustement => 'New quantity (actual counted value) *';

  @override
  String get ajustementHelp =>
      'Enter the actual counted stock: it replaces the current quantity (not an addition or removal).';

  @override
  String get alerteDeleted => 'Alert deleted.';

  @override
  String get markAsRead => 'Mark as read';

  @override
  String get alerteMarkedAsRead => 'Alert marked as read.';

  @override
  String get noAlerte => 'No alerts';

  @override
  String get noAlerteMessage =>
      'All stock levels are above their minimum threshold.';

  @override
  String get statutNonLue => 'Unread';

  @override
  String get statutLue => 'Read';

  @override
  String get entrepotFab => 'Warehouse';

  @override
  String get entrepotDeleted => 'Warehouse deleted.';

  @override
  String get noEntrepot => 'No warehouses';

  @override
  String get noEntrepotMessage => 'Add a first storage location.';

  @override
  String get add => 'Add';

  @override
  String respPrefix(String name) {
    return 'Mgr. $name';
  }

  @override
  String get newEntrepot => 'New warehouse';

  @override
  String get editEntrepot => 'Edit warehouse';

  @override
  String get entrepotUpdated => 'Warehouse updated.';

  @override
  String get entrepotCreated => 'Warehouse created.';

  @override
  String get fieldNomRequired => 'Name *';

  @override
  String get nomRequired => 'Name is required';

  @override
  String get fieldAdresse => 'Address';

  @override
  String get fieldResponsable => 'Manager';

  @override
  String get selectHint => 'Select';

  @override
  String get categorieFab => 'Category';

  @override
  String get categorieDeleted => 'Category deleted.';

  @override
  String get noCategorie => 'No categories';

  @override
  String get noCategorieMessage =>
      'Create a first category to organize your items.';

  @override
  String get newCategorie => 'New category';

  @override
  String get editCategorie => 'Edit category';

  @override
  String get categorieUpdated => 'Category updated.';

  @override
  String get categorieCreated => 'Category created.';

  @override
  String get userFab => 'User';

  @override
  String get adminFab => 'Administrator';

  @override
  String get newAdmin => 'New administrator';

  @override
  String get userDeleted => 'User deleted.';

  @override
  String get cannotDeleteUserHistory =>
      'Cannot delete: this user has a history of movements or inventories.';

  @override
  String get cannotDeleteLastAdmin =>
      'Cannot delete the company\'s last administrator.';

  @override
  String get noUser => 'No users';

  @override
  String get noUserMessage => 'Add a first user.';

  @override
  String get inactif => 'Inactive';

  @override
  String get newUser => 'New user';

  @override
  String get userCreated => 'User created.';

  @override
  String get fieldNom => 'Last name';

  @override
  String get nomRequiredShort => 'Name required.';

  @override
  String get fieldPrenom => 'First name';

  @override
  String get emailRequiredShort => 'Email required.';

  @override
  String get passwordMin => 'At least 4 characters.';

  @override
  String get fieldRole => 'Role';

  @override
  String get chooseEntreprise => 'Choose a company.';

  @override
  String get roleSuperAdmin => 'Super admin';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleGestionnaire => 'Manager';

  @override
  String get roleMagasinier => 'Storekeeper';

  @override
  String get roleDecideur => 'Decision maker';

  @override
  String get entrepriseFab => 'Company';

  @override
  String get noEntreprise => 'No companies';

  @override
  String get noEntrepriseMessage => 'Create a first company.';

  @override
  String get statutActive => 'Active';

  @override
  String get statutInactive => 'Inactive';

  @override
  String get newEntreprise => 'New company';

  @override
  String get entrepriseCreated => 'Company created.';

  @override
  String get entrepriseDeleted => 'Company deleted.';

  @override
  String get deleteEntreprise => 'Delete company';

  @override
  String get deleteEntrepriseTitle => 'Delete company?';

  @override
  String deleteEntrepriseWarning(String name) {
    return 'This action is IRREVERSIBLE. All data for \"$name\" (users, products, movements, stock…) will be permanently deleted.';
  }

  @override
  String get deleteEntrepriseConfirmPrompt =>
      'To confirm, type the exact company name:';

  @override
  String get deleteEntrepriseConfirmHint => 'Company name';

  @override
  String get fieldTelephone => 'Phone';

  @override
  String get retry => 'Retry';

  @override
  String get errorTitle => 'Oops, connection failed';

  @override
  String errorUnexpected(Object error) {
    return 'An unexpected error occurred.\n$error';
  }

  @override
  String get noDataReceived => 'No data received.';

  @override
  String get genericError => 'An error occurred.';

  @override
  String get confirmDeleteTitle => 'Delete?';

  @override
  String confirmDeleteMessage(String name) {
    return '“$name” will be permanently deleted.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String apiServerUnreachable(String url) {
    return 'Unable to reach the server.\n\nPossible causes:\n• The backend is not running on the PC.\n• The phone and PC are not on the same WiFi.\n• The server address has changed (PC IP).\n\nTarget server: $url';
  }

  @override
  String get apiBadRequest => 'Invalid request. Check the entered fields.';

  @override
  String get apiUnauthorized => 'Access denied.';

  @override
  String get apiNotFound => 'Resource not found.';

  @override
  String get apiServerError => 'Internal server error.';

  @override
  String get navInventaires => 'Inventories';

  @override
  String get newInventaire => 'New inventory';

  @override
  String get noInventaire => 'No inventory';

  @override
  String get noInventaireMessage =>
      'Start your first inventory to count your stock.';

  @override
  String get statutEnCours => 'In progress';

  @override
  String get statutCloture => 'Closed';

  @override
  String get startInventaireTitle => 'Start an inventory';

  @override
  String get selectEntrepotToCount => 'Select the warehouse to count';

  @override
  String get inventaireStarted => 'Inventory started.';

  @override
  String get inventaireDetailTitle => 'Inventory count';

  @override
  String get quantiteTheorique => 'Theoretical quantity';

  @override
  String get quantitePhysique => 'Physical quantity';

  @override
  String get ecartLabel => 'Variance';

  @override
  String get theoriqueShort => 'Theo.';

  @override
  String get physiqueShort => 'Physical';

  @override
  String get countSaved => 'Count saved.';

  @override
  String get recapLignes => 'Lines';

  @override
  String get recapEcarts => 'Variances';

  @override
  String get scan => 'Scan';

  @override
  String get scanArticle => 'Scan an item';

  @override
  String get closeInventaire => 'Close inventory';

  @override
  String get closeInventaireConfirmTitle => 'Close the inventory?';

  @override
  String get closeInventaireConfirmMessage =>
      'Stock adjustments will be applied and the inventory can no longer be modified.';

  @override
  String get confirm => 'Confirm';

  @override
  String get inventaireClosed => 'Inventory closed.';

  @override
  String get clotureResumeTitle => 'Closing summary';

  @override
  String resumeLignesComptees(Object counted, Object total) {
    return 'Lines counted: $counted of $total';
  }

  @override
  String resumeEcartsCount(Object count) {
    return 'Variances found: $count';
  }

  @override
  String resumeAjustementsCount(Object count) {
    return 'Adjustments applied: $count';
  }

  @override
  String get readOnlyInventaire => 'Inventory closed — read only.';

  @override
  String get closeDialog => 'Close';

  @override
  String get emptyLignes => 'No line in this inventory.';

  @override
  String get addArticleToInventaire => 'Add item';

  @override
  String addArticleQuestion(String name) {
    return 'Item “$name” is not in the inventory. Add it?';
  }

  @override
  String get articleAdded => 'Item added to the inventory.';

  @override
  String get enterPhysicalQuantity => 'Enter the physical quantity';

  @override
  String get scannerTitle => 'Scan an item';

  @override
  String get scannerHint => 'Position the barcode within the frame';

  @override
  String get manualEntry => 'Manual entry';

  @override
  String get enterCodeManually => 'Enter the code';

  @override
  String get cameraPermissionDenied => 'Camera permission denied';

  @override
  String get cameraPermissionDeniedMessage =>
      'Allow camera access to scan, or use manual entry.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get cameraError => 'Unable to open the camera.';

  @override
  String get articleNotFound => 'Item not found';

  @override
  String articleNotFoundForCode(String code) {
    return 'No item matches the code “$code”.';
  }

  @override
  String get validate => 'Submit';

  @override
  String get toggleTorch => 'Flashlight';

  @override
  String get showQr => 'Show QR';

  @override
  String get noCodeForQr => 'No code available to generate a QR.';

  @override
  String get exportLabel => 'Export';

  @override
  String get printLabel => 'Print';

  @override
  String get editEntreprise => 'Edit company';

  @override
  String get entrepriseUpdated => 'Company updated.';

  @override
  String get entrepriseActiveToggle => 'Company active';

  @override
  String get editUser => 'Edit user';

  @override
  String get userUpdated => 'User updated.';

  @override
  String get passwordOptionalHint => 'Leave empty to keep the current password';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get filterReset => 'Reset';

  @override
  String get filterApply => 'Apply';

  @override
  String get filterPeriod => 'Period';

  @override
  String get filterPeriodToday => 'Today';

  @override
  String get filterPeriod7Days => '7 days';

  @override
  String get filterPeriod30Days => '30 days';

  @override
  String get filterPeriodAll => 'All';

  @override
  String get filterPeriodCustom => 'Custom';

  @override
  String get filterChooseDateRange => 'Choose a date range';

  @override
  String get filterArticle => 'Item';

  @override
  String get filterArticleAll => 'All items';

  @override
  String get filterEntrepot => 'Warehouse';

  @override
  String get filterEntrepotAll => 'All warehouses';

  @override
  String get filterCategoryAll => 'All categories';

  @override
  String get filterStockStatus => 'Stock status';

  @override
  String get filterStockStatusAll => 'All';

  @override
  String get filterStockStatusOk => 'Stock OK';
}
