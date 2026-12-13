import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la langue'**
  String get selectLanguage;

  /// No description provided for @navPrevisions.
  ///
  /// In fr, this message translates to:
  /// **'Prévisions'**
  String get navPrevisions;

  /// No description provided for @previsionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prévision'**
  String get previsionTitle;

  /// No description provided for @previsionRiskSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Articles à risque'**
  String get previsionRiskSubtitle;

  /// No description provided for @previsionShowButton.
  ///
  /// In fr, this message translates to:
  /// **'Voir la prévision'**
  String get previsionShowButton;

  /// No description provided for @noPrevisions.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prévision'**
  String get noPrevisions;

  /// No description provided for @noPrevisionsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun article à analyser pour le moment.'**
  String get noPrevisionsMessage;

  /// No description provided for @previsionStockCurrent.
  ///
  /// In fr, this message translates to:
  /// **'Stock actuel'**
  String get previsionStockCurrent;

  /// No description provided for @previsionDaysBeforeRupture.
  ///
  /// In fr, this message translates to:
  /// **'Jours avant rupture'**
  String get previsionDaysBeforeRupture;

  /// No description provided for @previsionDaysUnit.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =0{0 jour} =1{1 jour} other{{days} jours}}'**
  String previsionDaysUnit(int days);

  /// No description provided for @previsionRiskRupture.
  ///
  /// In fr, this message translates to:
  /// **'Rupture'**
  String get previsionRiskRupture;

  /// No description provided for @previsionRiskImminent.
  ///
  /// In fr, this message translates to:
  /// **'Rupture imminente'**
  String get previsionRiskImminent;

  /// No description provided for @previsionRiskWatch.
  ///
  /// In fr, this message translates to:
  /// **'À surveiller'**
  String get previsionRiskWatch;

  /// No description provided for @previsionRiskOk.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get previsionRiskOk;

  /// No description provided for @previsionRiskInsufficient.
  ///
  /// In fr, this message translates to:
  /// **'Données insuffisantes'**
  String get previsionRiskInsufficient;

  /// No description provided for @previsionConsoDaily.
  ///
  /// In fr, this message translates to:
  /// **'Conso. moyenne / jour'**
  String get previsionConsoDaily;

  /// No description provided for @previsionConsoWeekly.
  ///
  /// In fr, this message translates to:
  /// **'Conso. moyenne / semaine'**
  String get previsionConsoWeekly;

  /// No description provided for @previsionRuptureDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de rupture estimée'**
  String get previsionRuptureDate;

  /// No description provided for @previsionReapproSuggested.
  ///
  /// In fr, this message translates to:
  /// **'Réappro. suggéré'**
  String get previsionReapproSuggested;

  /// No description provided for @previsionReliability.
  ///
  /// In fr, this message translates to:
  /// **'Fiabilité'**
  String get previsionReliability;

  /// No description provided for @previsionReliabilityLow.
  ///
  /// In fr, this message translates to:
  /// **'Faible'**
  String get previsionReliabilityLow;

  /// No description provided for @previsionReliabilityMedium.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne'**
  String get previsionReliabilityMedium;

  /// No description provided for @previsionReliabilityGood.
  ///
  /// In fr, this message translates to:
  /// **'Bonne'**
  String get previsionReliabilityGood;

  /// No description provided for @previsionLowReliabilityHint.
  ///
  /// In fr, this message translates to:
  /// **'Historique insuffisant pour une prévision fiable.'**
  String get previsionLowReliabilityHint;

  /// No description provided for @previsionConsoHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique de consommation'**
  String get previsionConsoHistory;

  /// No description provided for @previsionNoHistory.
  ///
  /// In fr, this message translates to:
  /// **'Pas assez de données pour tracer un graphique.'**
  String get previsionNoHistory;

  /// No description provided for @previsionWindowDays.
  ///
  /// In fr, this message translates to:
  /// **'Fenêtre d\'analyse : {days} jours'**
  String previsionWindowDays(int days);

  /// No description provided for @previsionChartUnitHint.
  ///
  /// In fr, this message translates to:
  /// **'Quantité consommée par semaine'**
  String get previsionChartUnitHint;

  /// No description provided for @navRapports.
  ///
  /// In fr, this message translates to:
  /// **'Rapports'**
  String get navRapports;

  /// No description provided for @rapportsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rapports'**
  String get rapportsTitle;

  /// No description provided for @rapportsExportPdf.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en PDF'**
  String get rapportsExportPdf;

  /// No description provided for @rapportsExporting.
  ///
  /// In fr, this message translates to:
  /// **'Génération du PDF…'**
  String get rapportsExporting;

  /// No description provided for @rapportPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Période'**
  String get rapportPeriod;

  /// No description provided for @rapportDaysShort.
  ///
  /// In fr, this message translates to:
  /// **'{days} j'**
  String rapportDaysShort(int days);

  /// No description provided for @rapportEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune donnée de rapport'**
  String get rapportEmptyTitle;

  /// No description provided for @rapportEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les rapports apparaîtront dès que vous aurez des articles et des mouvements.'**
  String get rapportEmptyMessage;

  /// No description provided for @rapportNoData.
  ///
  /// In fr, this message translates to:
  /// **'Pas assez de données pour tracer ce graphique.'**
  String get rapportNoData;

  /// No description provided for @rapportTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get rapportTotal;

  /// No description provided for @rapportSansCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Sans catégorie'**
  String get rapportSansCategorie;

  /// No description provided for @rapportSectionSynthese.
  ///
  /// In fr, this message translates to:
  /// **'Synthèse'**
  String get rapportSectionSynthese;

  /// No description provided for @rapportSectionMouvementsParJour.
  ///
  /// In fr, this message translates to:
  /// **'Mouvements par jour'**
  String get rapportSectionMouvementsParJour;

  /// No description provided for @rapportSectionRepartitionType.
  ///
  /// In fr, this message translates to:
  /// **'Répartition par type'**
  String get rapportSectionRepartitionType;

  /// No description provided for @rapportSectionTopArticles.
  ///
  /// In fr, this message translates to:
  /// **'Top articles'**
  String get rapportSectionTopArticles;

  /// No description provided for @rapportSectionValeurCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Valeur par catégorie'**
  String get rapportSectionValeurCategorie;

  /// No description provided for @rapportSectionReappro.
  ///
  /// In fr, this message translates to:
  /// **'À réapprovisionner'**
  String get rapportSectionReappro;

  /// No description provided for @rapportKpiArticles.
  ///
  /// In fr, this message translates to:
  /// **'Articles'**
  String get rapportKpiArticles;

  /// No description provided for @rapportKpiValeurStock.
  ///
  /// In fr, this message translates to:
  /// **'Valeur du stock'**
  String get rapportKpiValeurStock;

  /// No description provided for @rapportKpiAlertesActives.
  ///
  /// In fr, this message translates to:
  /// **'Alertes actives'**
  String get rapportKpiAlertesActives;

  /// No description provided for @rapportKpiSousSeuil.
  ///
  /// In fr, this message translates to:
  /// **'Articles sous seuil'**
  String get rapportKpiSousSeuil;

  /// No description provided for @rapportKpiMouvements30j.
  ///
  /// In fr, this message translates to:
  /// **'Mouvements (30 j)'**
  String get rapportKpiMouvements30j;

  /// No description provided for @rapportKpiEntrepots.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôts'**
  String get rapportKpiEntrepots;

  /// No description provided for @rapportEntrees.
  ///
  /// In fr, this message translates to:
  /// **'Entrées'**
  String get rapportEntrees;

  /// No description provided for @rapportSorties.
  ///
  /// In fr, this message translates to:
  /// **'Sorties'**
  String get rapportSorties;

  /// No description provided for @rapportMouvementsParJourHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrées et sorties sur la période'**
  String get rapportMouvementsParJourHint;

  /// No description provided for @rapportTopArticlesHint.
  ///
  /// In fr, this message translates to:
  /// **'Articles les plus sortis sur la période'**
  String get rapportTopArticlesHint;

  /// No description provided for @rapportValeurCategorieHint.
  ///
  /// In fr, this message translates to:
  /// **'Répartition de la valeur du stock'**
  String get rapportValeurCategorieHint;

  /// No description provided for @rapportStatusRupture.
  ///
  /// In fr, this message translates to:
  /// **'Rupture'**
  String get rapportStatusRupture;

  /// No description provided for @rapportStatusSousSeuil.
  ///
  /// In fr, this message translates to:
  /// **'Sous seuil'**
  String get rapportStatusSousSeuil;

  /// No description provided for @rapportNoReappro.
  ///
  /// In fr, this message translates to:
  /// **'Aucun article sous le seuil mini.'**
  String get rapportNoReappro;

  /// No description provided for @rapportStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock'**
  String get rapportStock;

  /// No description provided for @rapportSeuil.
  ///
  /// In fr, this message translates to:
  /// **'Seuil'**
  String get rapportSeuil;

  /// No description provided for @rapportManque.
  ///
  /// In fr, this message translates to:
  /// **'Manque'**
  String get rapportManque;

  /// No description provided for @rapportPdfHeading.
  ///
  /// In fr, this message translates to:
  /// **'Rapport de stock'**
  String get rapportPdfHeading;

  /// No description provided for @rapportPdfEditionDate.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'édition'**
  String get rapportPdfEditionDate;

  /// No description provided for @rapportPdfPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Période d\'analyse'**
  String get rapportPdfPeriod;

  /// No description provided for @rapportPdfColIndicateur.
  ///
  /// In fr, this message translates to:
  /// **'Indicateur'**
  String get rapportPdfColIndicateur;

  /// No description provided for @rapportPdfColValeur.
  ///
  /// In fr, this message translates to:
  /// **'Valeur'**
  String get rapportPdfColValeur;

  /// No description provided for @rapportPdfColArticle.
  ///
  /// In fr, this message translates to:
  /// **'Article'**
  String get rapportPdfColArticle;

  /// No description provided for @rapportPdfColCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get rapportPdfColCategorie;

  /// No description provided for @rapportPdfColType.
  ///
  /// In fr, this message translates to:
  /// **'Type'**
  String get rapportPdfColType;

  /// No description provided for @rapportPdfColNombre.
  ///
  /// In fr, this message translates to:
  /// **'Nombre'**
  String get rapportPdfColNombre;

  /// No description provided for @rapportPdfColQuantite.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get rapportPdfColQuantite;

  /// No description provided for @rapportPdfColDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get rapportPdfColDate;

  /// No description provided for @rapportPdfFooter.
  ///
  /// In fr, this message translates to:
  /// **'Généré par Inventiq'**
  String get rapportPdfFooter;

  /// No description provided for @navDashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord'**
  String get navDashboard;

  /// No description provided for @navDashboardShort.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navDashboardShort;

  /// No description provided for @navArticles.
  ///
  /// In fr, this message translates to:
  /// **'Articles'**
  String get navArticles;

  /// No description provided for @navMouvements.
  ///
  /// In fr, this message translates to:
  /// **'Mouvements de stock'**
  String get navMouvements;

  /// No description provided for @navMouvementsShort.
  ///
  /// In fr, this message translates to:
  /// **'Mouvements'**
  String get navMouvementsShort;

  /// No description provided for @navAlertes.
  ///
  /// In fr, this message translates to:
  /// **'Alertes'**
  String get navAlertes;

  /// No description provided for @navEntrepots.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôts'**
  String get navEntrepots;

  /// No description provided for @navCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get navCategories;

  /// No description provided for @navUtilisateurs.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs'**
  String get navUtilisateurs;

  /// No description provided for @navEntreprises.
  ///
  /// In fr, this message translates to:
  /// **'Entreprises'**
  String get navEntreprises;

  /// No description provided for @navPlatformDashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord plateforme'**
  String get navPlatformDashboard;

  /// No description provided for @navPlatformDashboardShort.
  ///
  /// In fr, this message translates to:
  /// **'Plateforme'**
  String get navPlatformDashboardShort;

  /// No description provided for @platformScope.
  ///
  /// In fr, this message translates to:
  /// **'Administration plateforme'**
  String get platformScope;

  /// No description provided for @platformOverview.
  ///
  /// In fr, this message translates to:
  /// **'Vue d\'ensemble de la plateforme'**
  String get platformOverview;

  /// No description provided for @platformManagement.
  ///
  /// In fr, this message translates to:
  /// **'Gestion de la plateforme'**
  String get platformManagement;

  /// No description provided for @indicatorEntreprises.
  ///
  /// In fr, this message translates to:
  /// **'Entreprises'**
  String get indicatorEntreprises;

  /// No description provided for @indicatorEntreprisesActives.
  ///
  /// In fr, this message translates to:
  /// **'Entreprises actives'**
  String get indicatorEntreprisesActives;

  /// No description provided for @indicatorUtilisateurs.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs'**
  String get indicatorUtilisateurs;

  /// No description provided for @shortcutManageEntreprises.
  ///
  /// In fr, this message translates to:
  /// **'Gérer les entreprises'**
  String get shortcutManageEntreprises;

  /// No description provided for @shortcutManageEntreprisesSub.
  ///
  /// In fr, this message translates to:
  /// **'Créer, activer ou désactiver'**
  String get shortcutManageEntreprisesSub;

  /// No description provided for @shortcutManageUsers.
  ///
  /// In fr, this message translates to:
  /// **'Gérer les utilisateurs'**
  String get shortcutManageUsers;

  /// No description provided for @shortcutManageUsersSub.
  ///
  /// In fr, this message translates to:
  /// **'Créer des comptes administrateurs'**
  String get shortcutManageUsersSub;

  /// No description provided for @sectionConfiguration.
  ///
  /// In fr, this message translates to:
  /// **'CONFIGURATION'**
  String get sectionConfiguration;

  /// No description provided for @sectionAdministration.
  ///
  /// In fr, this message translates to:
  /// **'ADMINISTRATION'**
  String get sectionAdministration;

  /// No description provided for @drawerLogout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get drawerLogout;

  /// No description provided for @appVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version 1.0.0'**
  String get appVersion;

  /// No description provided for @defaultUser.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get defaultUser;

  /// No description provided for @allEntreprises.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les entreprises'**
  String get allEntreprises;

  /// No description provided for @entrepriseNumber.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise #{id}'**
  String entrepriseNumber(Object id);

  /// No description provided for @activeEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise active'**
  String get activeEntreprise;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous à votre espace'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @loginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginButton;

  /// No description provided for @emailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre email.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Email invalide.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre mot de passe.'**
  String get passwordRequired;

  /// No description provided for @loginErrorInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe incorrect.'**
  String get loginErrorInvalidCredentials;

  /// No description provided for @loginErrorEntrepriseDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise désactivée. Contactez votre administrateur.'**
  String get loginErrorEntrepriseDisabled;

  /// No description provided for @loginErrorServerUnreachable.
  ///
  /// In fr, this message translates to:
  /// **'Serveur injoignable à {url}. Vérifiez le WiFi et l\'\'IP du PC.'**
  String loginErrorServerUnreachable(String url);

  /// No description provided for @loginErrorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Échec de la connexion. Réessayez.'**
  String get loginErrorGeneric;

  /// No description provided for @appTagline.
  ///
  /// In fr, this message translates to:
  /// **'Maîtrisez vos stocks, en toute intelligence.'**
  String get appTagline;

  /// No description provided for @refresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get refresh;

  /// No description provided for @overview.
  ///
  /// In fr, this message translates to:
  /// **'Vue d\'ensemble'**
  String get overview;

  /// No description provided for @shortcuts.
  ///
  /// In fr, this message translates to:
  /// **'Raccourcis'**
  String get shortcuts;

  /// No description provided for @latestAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Dernières alertes'**
  String get latestAlerts;

  /// No description provided for @shortcutNewArticle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel article'**
  String get shortcutNewArticle;

  /// No description provided for @shortcutNewArticleSub.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un produit au catalogue'**
  String get shortcutNewArticleSub;

  /// No description provided for @shortcutNewMouvement.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer un mouvement'**
  String get shortcutNewMouvement;

  /// No description provided for @shortcutNewMouvementSub.
  ///
  /// In fr, this message translates to:
  /// **'Entrée ou sortie de stock'**
  String get shortcutNewMouvementSub;

  /// No description provided for @shortcutCategories.
  ///
  /// In fr, this message translates to:
  /// **'Gérer les catégories'**
  String get shortcutCategories;

  /// No description provided for @shortcutCategoriesSub.
  ///
  /// In fr, this message translates to:
  /// **'Organiser le catalogue'**
  String get shortcutCategoriesSub;

  /// No description provided for @indicatorArticles.
  ///
  /// In fr, this message translates to:
  /// **'Articles'**
  String get indicatorArticles;

  /// No description provided for @indicatorAlertsActive.
  ///
  /// In fr, this message translates to:
  /// **'Alertes en cours'**
  String get indicatorAlertsActive;

  /// No description provided for @indicatorEntrepots.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôts'**
  String get indicatorEntrepots;

  /// No description provided for @indicatorEstimatedValue.
  ///
  /// In fr, this message translates to:
  /// **'Valeur estimée'**
  String get indicatorEstimatedValue;

  /// No description provided for @noAlertsHint.
  ///
  /// In fr, this message translates to:
  /// **'Aucune alerte. Tout est sous contrôle.'**
  String get noAlertsHint;

  /// No description provided for @alertFallbackTitle.
  ///
  /// In fr, this message translates to:
  /// **'Alerte'**
  String get alertFallbackTitle;

  /// No description provided for @articleFab.
  ///
  /// In fr, this message translates to:
  /// **'Article'**
  String get articleFab;

  /// No description provided for @searchArticleHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un article…'**
  String get searchArticleHint;

  /// No description provided for @search.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get search;

  /// No description provided for @searchMouvementHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un mouvement…'**
  String get searchMouvementHint;

  /// No description provided for @searchAlerteHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une alerte…'**
  String get searchAlerteHint;

  /// No description provided for @searchEntrepriseHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une entreprise…'**
  String get searchEntrepriseHint;

  /// No description provided for @searchUserHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un utilisateur…'**
  String get searchUserHint;

  /// No description provided for @noResultsGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Aucun élément ne correspond à votre recherche.'**
  String get noResultsGeneric;

  /// No description provided for @phoneExactly8.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro doit contenir exactement 8 chiffres.'**
  String get phoneExactly8;

  /// No description provided for @phoneFormat234.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro doit faire 8 chiffres et commencer par 2, 3 ou 4.'**
  String get phoneFormat234;

  /// No description provided for @noResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get noResults;

  /// No description provided for @noResultsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun article ne correspond à « {query} ».'**
  String noResultsMessage(String query);

  /// No description provided for @noArticles.
  ///
  /// In fr, this message translates to:
  /// **'Aucun article'**
  String get noArticles;

  /// No description provided for @noArticlesEditable.
  ///
  /// In fr, this message translates to:
  /// **'Commencez par ajouter votre premier article.'**
  String get noArticlesEditable;

  /// No description provided for @noArticlesReadonly.
  ///
  /// In fr, this message translates to:
  /// **'Aucun article à afficher.'**
  String get noArticlesReadonly;

  /// No description provided for @addArticle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un article'**
  String get addArticle;

  /// No description provided for @refPrefix.
  ///
  /// In fr, this message translates to:
  /// **'Réf. {ref}'**
  String refPrefix(String ref);

  /// No description provided for @noCategory.
  ///
  /// In fr, this message translates to:
  /// **'Sans catégorie'**
  String get noCategory;

  /// No description provided for @stockLow.
  ///
  /// In fr, this message translates to:
  /// **'Stock bas'**
  String get stockLow;

  /// No description provided for @stockCount.
  ///
  /// In fr, this message translates to:
  /// **'Stock {count}'**
  String stockCount(Object count);

  /// No description provided for @articleDetailTitle.
  ///
  /// In fr, this message translates to:
  /// **'Détail article'**
  String get articleDetailTitle;

  /// No description provided for @deleteArticleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l\'article ?'**
  String get deleteArticleTitle;

  /// No description provided for @deleteArticleMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est irréversible.\n« {name} » sera supprimé.'**
  String deleteArticleMessage(String name);

  /// No description provided for @articleDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Article supprimé.'**
  String get articleDeleted;

  /// No description provided for @noReference.
  ///
  /// In fr, this message translates to:
  /// **'Sans référence'**
  String get noReference;

  /// No description provided for @stockTotal.
  ///
  /// In fr, this message translates to:
  /// **'Stock total'**
  String get stockTotal;

  /// No description provided for @seuilMinShort.
  ///
  /// In fr, this message translates to:
  /// **'Seuil min.'**
  String get seuilMinShort;

  /// No description provided for @stockBelowThreshold.
  ///
  /// In fr, this message translates to:
  /// **'Stock au niveau ou sous le seuil minimum.'**
  String get stockBelowThreshold;

  /// No description provided for @informations.
  ///
  /// In fr, this message translates to:
  /// **'Informations'**
  String get informations;

  /// No description provided for @fieldCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get fieldCategory;

  /// No description provided for @fieldUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get fieldUnit;

  /// No description provided for @fieldBarcode.
  ///
  /// In fr, this message translates to:
  /// **'Code-barre'**
  String get fieldBarcode;

  /// No description provided for @fieldDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// No description provided for @stockByWarehouse.
  ///
  /// In fr, this message translates to:
  /// **'Stock par entrepôt'**
  String get stockByWarehouse;

  /// No description provided for @noStockForArticle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun stock enregistré pour cet article.'**
  String get noStockForArticle;

  /// No description provided for @entrepotNumber.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt #{id}'**
  String entrepotNumber(Object id);

  /// No description provided for @modify.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get modify;

  /// No description provided for @actions.
  ///
  /// In fr, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @activate.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get activate;

  /// No description provided for @deactivate.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get deactivate;

  /// No description provided for @myProfile.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get myProfile;

  /// No description provided for @editMyProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon profil'**
  String get editMyProfile;

  /// No description provided for @profileUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour'**
  String get profileUpdated;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @newArticle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel article'**
  String get newArticle;

  /// No description provided for @editArticle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'article'**
  String get editArticle;

  /// No description provided for @selectWarehouseForArticle.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez un entrepôt pour l\'article.'**
  String get selectWarehouseForArticle;

  /// No description provided for @articleUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Article mis à jour.'**
  String get articleUpdated;

  /// No description provided for @articleCreated.
  ///
  /// In fr, this message translates to:
  /// **'Article créé.'**
  String get articleCreated;

  /// No description provided for @fieldDesignationRequired.
  ///
  /// In fr, this message translates to:
  /// **'Désignation *'**
  String get fieldDesignationRequired;

  /// No description provided for @designationHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Ciment 50kg'**
  String get designationHint;

  /// No description provided for @designationRequiredError.
  ///
  /// In fr, this message translates to:
  /// **'La désignation est obligatoire'**
  String get designationRequiredError;

  /// No description provided for @fieldReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence'**
  String get fieldReference;

  /// No description provided for @referenceHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. ART-001'**
  String get referenceHint;

  /// No description provided for @fieldPrixUnitaire.
  ///
  /// In fr, this message translates to:
  /// **'Prix unitaire'**
  String get fieldPrixUnitaire;

  /// No description provided for @prixHint.
  ///
  /// In fr, this message translates to:
  /// **'0.00'**
  String get prixHint;

  /// No description provided for @invalidNumber.
  ///
  /// In fr, this message translates to:
  /// **'Nombre invalide'**
  String get invalidNumber;

  /// No description provided for @mustBePositive.
  ///
  /// In fr, this message translates to:
  /// **'Doit être positif'**
  String get mustBePositive;

  /// No description provided for @seuilHint.
  ///
  /// In fr, this message translates to:
  /// **'0'**
  String get seuilHint;

  /// No description provided for @invalidInteger.
  ///
  /// In fr, this message translates to:
  /// **'Entier invalide'**
  String get invalidInteger;

  /// No description provided for @uniteHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. pièce, kg, litre'**
  String get uniteHint;

  /// No description provided for @selectCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner une catégorie'**
  String get selectCategorie;

  /// No description provided for @optionNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get optionNone;

  /// No description provided for @fieldEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise'**
  String get fieldEntreprise;

  /// No description provided for @selectEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner une entreprise'**
  String get selectEntreprise;

  /// No description provided for @fieldEntrepotRequired.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt *'**
  String get fieldEntrepotRequired;

  /// No description provided for @selectEntrepot.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner un entrepôt'**
  String get selectEntrepot;

  /// No description provided for @entrepotRequired.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt obligatoire'**
  String get entrepotRequired;

  /// No description provided for @fieldQuantiteInitiale.
  ///
  /// In fr, this message translates to:
  /// **'Quantité initiale'**
  String get fieldQuantiteInitiale;

  /// No description provided for @codeBarreHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. 6112000123456'**
  String get codeBarreHint;

  /// No description provided for @fieldImageUrl.
  ///
  /// In fr, this message translates to:
  /// **'URL de l\'image'**
  String get fieldImageUrl;

  /// No description provided for @imageUrlHint.
  ///
  /// In fr, this message translates to:
  /// **'https://…'**
  String get imageUrlHint;

  /// No description provided for @descriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Notes, caractéristiques…'**
  String get descriptionHint;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @create.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get create;

  /// No description provided for @mouvementFab.
  ///
  /// In fr, this message translates to:
  /// **'Mouvement'**
  String get mouvementFab;

  /// No description provided for @noMouvement.
  ///
  /// In fr, this message translates to:
  /// **'Aucun mouvement'**
  String get noMouvement;

  /// No description provided for @noMouvementMessage.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrez une première entrée ou sortie de stock.'**
  String get noMouvementMessage;

  /// No description provided for @newMouvementButton.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mouvement'**
  String get newMouvementButton;

  /// No description provided for @articleNumber.
  ///
  /// In fr, this message translates to:
  /// **'Article #{id}'**
  String articleNumber(Object id);

  /// No description provided for @typeEntree.
  ///
  /// In fr, this message translates to:
  /// **'Entrée'**
  String get typeEntree;

  /// No description provided for @typeSortie.
  ///
  /// In fr, this message translates to:
  /// **'Sortie'**
  String get typeSortie;

  /// No description provided for @typeTransfert.
  ///
  /// In fr, this message translates to:
  /// **'Transfert'**
  String get typeTransfert;

  /// No description provided for @typeAjustement.
  ///
  /// In fr, this message translates to:
  /// **'Ajustement'**
  String get typeAjustement;

  /// No description provided for @newMouvementTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mouvement'**
  String get newMouvementTitle;

  /// No description provided for @selectArticleError.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez un article.'**
  String get selectArticleError;

  /// No description provided for @mouvementSaved.
  ///
  /// In fr, this message translates to:
  /// **'Mouvement enregistré.'**
  String get mouvementSaved;

  /// No description provided for @typeMouvement.
  ///
  /// In fr, this message translates to:
  /// **'Type de mouvement'**
  String get typeMouvement;

  /// No description provided for @fieldArticleRequired.
  ///
  /// In fr, this message translates to:
  /// **'Article *'**
  String get fieldArticleRequired;

  /// No description provided for @articleRequired.
  ///
  /// In fr, this message translates to:
  /// **'Article obligatoire'**
  String get articleRequired;

  /// No description provided for @fieldQuantiteRequired.
  ///
  /// In fr, this message translates to:
  /// **'Quantité *'**
  String get fieldQuantiteRequired;

  /// No description provided for @quantiteRequired.
  ///
  /// In fr, this message translates to:
  /// **'La quantité est obligatoire'**
  String get quantiteRequired;

  /// No description provided for @mustBeGreaterThanZero.
  ///
  /// In fr, this message translates to:
  /// **'Doit être supérieur à 0'**
  String get mustBeGreaterThanZero;

  /// No description provided for @fieldDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// No description provided for @fieldMotif.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get fieldMotif;

  /// No description provided for @motifHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. réception fournisseur, vente…'**
  String get motifHint;

  /// No description provided for @saveMouvement.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le mouvement'**
  String get saveMouvement;

  /// No description provided for @selectArticleHint.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner un article'**
  String get selectArticleHint;

  /// No description provided for @fieldEntrepotSource.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt source *'**
  String get fieldEntrepotSource;

  /// No description provided for @fieldEntrepotDestination.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt destination *'**
  String get fieldEntrepotDestination;

  /// No description provided for @entrepotDestinationRequired.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt de destination obligatoire'**
  String get entrepotDestinationRequired;

  /// No description provided for @sourceDestinationSame.
  ///
  /// In fr, this message translates to:
  /// **'La source et la destination doivent être différentes.'**
  String get sourceDestinationSame;

  /// No description provided for @fieldQuantiteTransfert.
  ///
  /// In fr, this message translates to:
  /// **'Quantité à transférer *'**
  String get fieldQuantiteTransfert;

  /// No description provided for @fieldQuantiteAjustement.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle quantité (valeur réelle constatée) *'**
  String get fieldQuantiteAjustement;

  /// No description provided for @ajustementHelp.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le stock réel constaté : il remplacera la quantité actuelle (ce n\'est pas un ajout ni un retrait).'**
  String get ajustementHelp;

  /// No description provided for @alerteDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Alerte supprimée.'**
  String get alerteDeleted;

  /// No description provided for @markAsRead.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme lu'**
  String get markAsRead;

  /// No description provided for @alerteMarkedAsRead.
  ///
  /// In fr, this message translates to:
  /// **'Alerte marquée comme lue.'**
  String get alerteMarkedAsRead;

  /// No description provided for @noAlerte.
  ///
  /// In fr, this message translates to:
  /// **'Aucune alerte'**
  String get noAlerte;

  /// No description provided for @noAlerteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Tous les stocks sont au-dessus de leur seuil minimum.'**
  String get noAlerteMessage;

  /// No description provided for @statutNonLue.
  ///
  /// In fr, this message translates to:
  /// **'Non lue'**
  String get statutNonLue;

  /// No description provided for @statutLue.
  ///
  /// In fr, this message translates to:
  /// **'Lue'**
  String get statutLue;

  /// No description provided for @entrepotFab.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt'**
  String get entrepotFab;

  /// No description provided for @entrepotDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt supprimé.'**
  String get entrepotDeleted;

  /// No description provided for @noEntrepot.
  ///
  /// In fr, this message translates to:
  /// **'Aucun entrepôt'**
  String get noEntrepot;

  /// No description provided for @noEntrepotMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un premier lieu de stockage.'**
  String get noEntrepotMessage;

  /// No description provided for @add.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get add;

  /// No description provided for @respPrefix.
  ///
  /// In fr, this message translates to:
  /// **'Resp. {name}'**
  String respPrefix(String name);

  /// No description provided for @newEntrepot.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel entrepôt'**
  String get newEntrepot;

  /// No description provided for @editEntrepot.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'entrepôt'**
  String get editEntrepot;

  /// No description provided for @entrepotUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt mis à jour.'**
  String get entrepotUpdated;

  /// No description provided for @entrepotCreated.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt créé.'**
  String get entrepotCreated;

  /// No description provided for @fieldNomRequired.
  ///
  /// In fr, this message translates to:
  /// **'Nom *'**
  String get fieldNomRequired;

  /// No description provided for @nomRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est obligatoire'**
  String get nomRequired;

  /// No description provided for @fieldAdresse.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get fieldAdresse;

  /// No description provided for @fieldResponsable.
  ///
  /// In fr, this message translates to:
  /// **'Responsable'**
  String get fieldResponsable;

  /// No description provided for @selectHint.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner'**
  String get selectHint;

  /// No description provided for @categorieFab.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get categorieFab;

  /// No description provided for @categorieDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie supprimée.'**
  String get categorieDeleted;

  /// No description provided for @noCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Aucune catégorie'**
  String get noCategorie;

  /// No description provided for @noCategorieMessage.
  ///
  /// In fr, this message translates to:
  /// **'Créez une première catégorie pour organiser vos articles.'**
  String get noCategorieMessage;

  /// No description provided for @newCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle catégorie'**
  String get newCategorie;

  /// No description provided for @editCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la catégorie'**
  String get editCategorie;

  /// No description provided for @categorieUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie mise à jour.'**
  String get categorieUpdated;

  /// No description provided for @categorieCreated.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie créée.'**
  String get categorieCreated;

  /// No description provided for @userFab.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get userFab;

  /// No description provided for @adminFab.
  ///
  /// In fr, this message translates to:
  /// **'Administrateur'**
  String get adminFab;

  /// No description provided for @newAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel administrateur'**
  String get newAdmin;

  /// No description provided for @userDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur supprimé.'**
  String get userDeleted;

  /// No description provided for @cannotDeleteUserHistory.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de supprimer : cet utilisateur a un historique de mouvements ou d\'inventaires.'**
  String get cannotDeleteUserHistory;

  /// No description provided for @cannotDeleteLastAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de supprimer le dernier administrateur de l\'entreprise.'**
  String get cannotDeleteLastAdmin;

  /// No description provided for @noUser.
  ///
  /// In fr, this message translates to:
  /// **'Aucun utilisateur'**
  String get noUser;

  /// No description provided for @noUserMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un premier utilisateur.'**
  String get noUserMessage;

  /// No description provided for @inactif.
  ///
  /// In fr, this message translates to:
  /// **'Inactif'**
  String get inactif;

  /// No description provided for @newUser.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel utilisateur'**
  String get newUser;

  /// No description provided for @userCreated.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur créé.'**
  String get userCreated;

  /// No description provided for @fieldNom.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get fieldNom;

  /// No description provided for @nomRequiredShort.
  ///
  /// In fr, this message translates to:
  /// **'Nom requis.'**
  String get nomRequiredShort;

  /// No description provided for @fieldPrenom.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get fieldPrenom;

  /// No description provided for @emailRequiredShort.
  ///
  /// In fr, this message translates to:
  /// **'Email requis.'**
  String get emailRequiredShort;

  /// No description provided for @passwordMin.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 4 caractères.'**
  String get passwordMin;

  /// No description provided for @fieldRole.
  ///
  /// In fr, this message translates to:
  /// **'Rôle'**
  String get fieldRole;

  /// No description provided for @chooseEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une entreprise.'**
  String get chooseEntreprise;

  /// No description provided for @roleSuperAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Super administrateur'**
  String get roleSuperAdmin;

  /// No description provided for @roleAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Administrateur'**
  String get roleAdmin;

  /// No description provided for @roleGestionnaire.
  ///
  /// In fr, this message translates to:
  /// **'Gestionnaire'**
  String get roleGestionnaire;

  /// No description provided for @roleMagasinier.
  ///
  /// In fr, this message translates to:
  /// **'Magasinier'**
  String get roleMagasinier;

  /// No description provided for @roleDecideur.
  ///
  /// In fr, this message translates to:
  /// **'Décideur'**
  String get roleDecideur;

  /// No description provided for @entrepriseFab.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise'**
  String get entrepriseFab;

  /// No description provided for @noEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Aucune entreprise'**
  String get noEntreprise;

  /// No description provided for @noEntrepriseMessage.
  ///
  /// In fr, this message translates to:
  /// **'Créez une première entreprise.'**
  String get noEntrepriseMessage;

  /// No description provided for @statutActive.
  ///
  /// In fr, this message translates to:
  /// **'Active'**
  String get statutActive;

  /// No description provided for @statutInactive.
  ///
  /// In fr, this message translates to:
  /// **'Inactive'**
  String get statutInactive;

  /// No description provided for @newEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle entreprise'**
  String get newEntreprise;

  /// No description provided for @entrepriseCreated.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise créée.'**
  String get entrepriseCreated;

  /// No description provided for @entrepriseDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise supprimée.'**
  String get entrepriseDeleted;

  /// No description provided for @deleteEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l\'entreprise'**
  String get deleteEntreprise;

  /// No description provided for @deleteEntrepriseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l\'entreprise ?'**
  String get deleteEntrepriseTitle;

  /// No description provided for @deleteEntrepriseWarning.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est IRRÉVERSIBLE. Toutes les données de « {name} » (utilisateurs, produits, mouvements, stocks…) seront définitivement supprimées.'**
  String deleteEntrepriseWarning(String name);

  /// No description provided for @deleteEntrepriseConfirmPrompt.
  ///
  /// In fr, this message translates to:
  /// **'Pour confirmer, tapez le nom exact de l\'entreprise :'**
  String get deleteEntrepriseConfirmPrompt;

  /// No description provided for @deleteEntrepriseConfirmHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'entreprise'**
  String get deleteEntrepriseConfirmHint;

  /// No description provided for @fieldTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get fieldTelephone;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @errorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Oups, connexion impossible'**
  String get errorTitle;

  /// No description provided for @errorUnexpected.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur inattendue est survenue.\n{error}'**
  String errorUnexpected(Object error);

  /// No description provided for @noDataReceived.
  ///
  /// In fr, this message translates to:
  /// **'Aucune donnée reçue.'**
  String get noDataReceived;

  /// No description provided for @genericError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue.'**
  String get genericError;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ?'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » sera définitivement supprimé.'**
  String confirmDeleteMessage(String name);

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @apiServerUnreachable.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre le serveur.\n\nCauses possibles :\n• Le backend n\'\'est pas démarré sur le PC.\n• Le téléphone et le PC ne sont pas sur le même WiFi.\n• L\'\'adresse du serveur a changé (IP du PC).\n\nServeur visé : {url}'**
  String apiServerUnreachable(String url);

  /// No description provided for @apiBadRequest.
  ///
  /// In fr, this message translates to:
  /// **'Requête invalide. Vérifiez les champs saisis.'**
  String get apiBadRequest;

  /// No description provided for @apiUnauthorized.
  ///
  /// In fr, this message translates to:
  /// **'Accès non autorisé.'**
  String get apiUnauthorized;

  /// No description provided for @apiNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ressource introuvable.'**
  String get apiNotFound;

  /// No description provided for @apiServerError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur interne du serveur.'**
  String get apiServerError;

  /// No description provided for @navInventaires.
  ///
  /// In fr, this message translates to:
  /// **'Inventaires'**
  String get navInventaires;

  /// No description provided for @newInventaire.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel inventaire'**
  String get newInventaire;

  /// No description provided for @noInventaire.
  ///
  /// In fr, this message translates to:
  /// **'Aucun inventaire'**
  String get noInventaire;

  /// No description provided for @noInventaireMessage.
  ///
  /// In fr, this message translates to:
  /// **'Démarrez un premier inventaire pour compter votre stock.'**
  String get noInventaireMessage;

  /// No description provided for @statutEnCours.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statutEnCours;

  /// No description provided for @statutCloture.
  ///
  /// In fr, this message translates to:
  /// **'Clôturé'**
  String get statutCloture;

  /// No description provided for @startInventaireTitle.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer un inventaire'**
  String get startInventaireTitle;

  /// No description provided for @selectEntrepotToCount.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez l\'entrepôt à inventorier'**
  String get selectEntrepotToCount;

  /// No description provided for @inventaireStarted.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire démarré.'**
  String get inventaireStarted;

  /// No description provided for @inventaireDetailTitle.
  ///
  /// In fr, this message translates to:
  /// **'Comptage d\'inventaire'**
  String get inventaireDetailTitle;

  /// No description provided for @quantiteTheorique.
  ///
  /// In fr, this message translates to:
  /// **'Quantité théorique'**
  String get quantiteTheorique;

  /// No description provided for @quantitePhysique.
  ///
  /// In fr, this message translates to:
  /// **'Quantité physique'**
  String get quantitePhysique;

  /// No description provided for @ecartLabel.
  ///
  /// In fr, this message translates to:
  /// **'Écart'**
  String get ecartLabel;

  /// No description provided for @theoriqueShort.
  ///
  /// In fr, this message translates to:
  /// **'Théo.'**
  String get theoriqueShort;

  /// No description provided for @physiqueShort.
  ///
  /// In fr, this message translates to:
  /// **'Physique'**
  String get physiqueShort;

  /// No description provided for @countSaved.
  ///
  /// In fr, this message translates to:
  /// **'Comptage enregistré.'**
  String get countSaved;

  /// No description provided for @recapLignes.
  ///
  /// In fr, this message translates to:
  /// **'Lignes'**
  String get recapLignes;

  /// No description provided for @recapEcarts.
  ///
  /// In fr, this message translates to:
  /// **'Écarts'**
  String get recapEcarts;

  /// No description provided for @scan.
  ///
  /// In fr, this message translates to:
  /// **'Scanner'**
  String get scan;

  /// No description provided for @scanArticle.
  ///
  /// In fr, this message translates to:
  /// **'Scanner un article'**
  String get scanArticle;

  /// No description provided for @closeInventaire.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer l\'inventaire'**
  String get closeInventaire;

  /// No description provided for @closeInventaireConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer l\'inventaire ?'**
  String get closeInventaireConfirmTitle;

  /// No description provided for @closeInventaireConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les ajustements de stock seront appliqués et l\'inventaire ne pourra plus être modifié.'**
  String get closeInventaireConfirmMessage;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirm;

  /// No description provided for @inventaireClosed.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire clôturé.'**
  String get inventaireClosed;

  /// No description provided for @clotureResumeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Résumé de la clôture'**
  String get clotureResumeTitle;

  /// No description provided for @resumeLignesComptees.
  ///
  /// In fr, this message translates to:
  /// **'Lignes comptées : {counted} sur {total}'**
  String resumeLignesComptees(Object counted, Object total);

  /// No description provided for @resumeEcartsCount.
  ///
  /// In fr, this message translates to:
  /// **'Écarts constatés : {count}'**
  String resumeEcartsCount(Object count);

  /// No description provided for @resumeAjustementsCount.
  ///
  /// In fr, this message translates to:
  /// **'Ajustements appliqués : {count}'**
  String resumeAjustementsCount(Object count);

  /// No description provided for @readOnlyInventaire.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire clôturé — lecture seule.'**
  String get readOnlyInventaire;

  /// No description provided for @closeDialog.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get closeDialog;

  /// No description provided for @emptyLignes.
  ///
  /// In fr, this message translates to:
  /// **'Aucune ligne dans cet inventaire.'**
  String get emptyLignes;

  /// No description provided for @addArticleToInventaire.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter l\'article'**
  String get addArticleToInventaire;

  /// No description provided for @addArticleQuestion.
  ///
  /// In fr, this message translates to:
  /// **'L\'article « {name} » n\'est pas dans l\'inventaire. L\'ajouter ?'**
  String addArticleQuestion(String name);

  /// No description provided for @articleAdded.
  ///
  /// In fr, this message translates to:
  /// **'Article ajouté à l\'inventaire.'**
  String get articleAdded;

  /// No description provided for @enterPhysicalQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Saisir la quantité physique'**
  String get enterPhysicalQuantity;

  /// No description provided for @scannerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Scanner un article'**
  String get scannerTitle;

  /// No description provided for @scannerHint.
  ///
  /// In fr, this message translates to:
  /// **'Placez le code-barres dans le cadre'**
  String get scannerHint;

  /// No description provided for @manualEntry.
  ///
  /// In fr, this message translates to:
  /// **'Saisie manuelle'**
  String get manualEntry;

  /// No description provided for @enterCodeManually.
  ///
  /// In fr, this message translates to:
  /// **'Entrer le code'**
  String get enterCodeManually;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In fr, this message translates to:
  /// **'Autorisation caméra refusée'**
  String get cameraPermissionDenied;

  /// No description provided for @cameraPermissionDeniedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Autorisez l\'accès à la caméra pour scanner, ou utilisez la saisie manuelle.'**
  String get cameraPermissionDeniedMessage;

  /// No description provided for @openSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get openSettings;

  /// No description provided for @cameraError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir la caméra.'**
  String get cameraError;

  /// No description provided for @articleNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Article introuvable'**
  String get articleNotFound;

  /// No description provided for @articleNotFoundForCode.
  ///
  /// In fr, this message translates to:
  /// **'Aucun article ne correspond au code « {code} ».'**
  String articleNotFoundForCode(String code);

  /// No description provided for @validate.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get validate;

  /// No description provided for @toggleTorch.
  ///
  /// In fr, this message translates to:
  /// **'Lampe torche'**
  String get toggleTorch;

  /// No description provided for @showQr.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le QR'**
  String get showQr;

  /// No description provided for @noCodeForQr.
  ///
  /// In fr, this message translates to:
  /// **'Aucun code disponible pour générer un QR.'**
  String get noCodeForQr;

  /// No description provided for @exportLabel.
  ///
  /// In fr, this message translates to:
  /// **'Exporter'**
  String get exportLabel;

  /// No description provided for @printLabel.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer'**
  String get printLabel;

  /// No description provided for @editEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'entreprise'**
  String get editEntreprise;

  /// No description provided for @entrepriseUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise mise à jour.'**
  String get entrepriseUpdated;

  /// No description provided for @entrepriseActiveToggle.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise active'**
  String get entrepriseActiveToggle;

  /// No description provided for @editUser.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'utilisateur'**
  String get editUser;

  /// No description provided for @userUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur mis à jour.'**
  String get userUpdated;

  /// No description provided for @passwordOptionalHint.
  ///
  /// In fr, this message translates to:
  /// **'Laisser vide pour conserver le mot de passe actuel'**
  String get passwordOptionalHint;

  /// No description provided for @filtersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get filtersTitle;

  /// No description provided for @filterReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get filterReset;

  /// No description provided for @filterApply.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get filterApply;

  /// No description provided for @filterPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Période'**
  String get filterPeriod;

  /// No description provided for @filterPeriodToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get filterPeriodToday;

  /// No description provided for @filterPeriod7Days.
  ///
  /// In fr, this message translates to:
  /// **'7 jours'**
  String get filterPeriod7Days;

  /// No description provided for @filterPeriod30Days.
  ///
  /// In fr, this message translates to:
  /// **'30 jours'**
  String get filterPeriod30Days;

  /// No description provided for @filterPeriodAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get filterPeriodAll;

  /// No description provided for @filterPeriodCustom.
  ///
  /// In fr, this message translates to:
  /// **'Personnalisé'**
  String get filterPeriodCustom;

  /// No description provided for @filterChooseDateRange.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une plage de dates'**
  String get filterChooseDateRange;

  /// No description provided for @filterArticle.
  ///
  /// In fr, this message translates to:
  /// **'Article'**
  String get filterArticle;

  /// No description provided for @filterArticleAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous les articles'**
  String get filterArticleAll;

  /// No description provided for @filterEntrepot.
  ///
  /// In fr, this message translates to:
  /// **'Entrepôt'**
  String get filterEntrepot;

  /// No description provided for @filterEntrepotAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous les entrepôts'**
  String get filterEntrepotAll;

  /// No description provided for @filterCategoryAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les catégories'**
  String get filterCategoryAll;

  /// No description provided for @filterStockStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut du stock'**
  String get filterStockStatus;

  /// No description provided for @filterStockStatusAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get filterStockStatusAll;

  /// No description provided for @filterStockStatusOk.
  ///
  /// In fr, this message translates to:
  /// **'Stock OK'**
  String get filterStockStatusOk;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
