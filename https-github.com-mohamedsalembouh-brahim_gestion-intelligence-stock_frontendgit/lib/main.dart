import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/navigation/route_observer.dart';
import 'core/network/api_service.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'screens/auth_gate.dart';
import 'services/admin_stats_service.dart';
import 'services/alerte_service.dart';
import 'services/article_service.dart';
import 'services/auth_service.dart';
import 'services/categorie_service.dart';
import 'services/dashboard_service.dart';
import 'services/entrepot_service.dart';
import 'services/entreprise_service.dart';
import 'services/inventaire_service.dart';
import 'services/mouvement_service.dart';
import 'services/prevision_service.dart';
import 'services/rapport_service.dart';
import 'services/stock_service.dart';
import 'services/utilisateur_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Charge les symboles de dates pour toutes les locales (fr, ar, en…).
  await initializeDateFormatting();
  // Restaure la langue choisie avant le premier rendu (évite un flash).
  final localeProvider = LocaleProvider();
  await localeProvider.load();
  runApp(StockMobileApp(localeProvider: localeProvider));
}

class StockMobileApp extends StatelessWidget {
  final LocaleProvider localeProvider;
  const StockMobileApp({super.key, required this.localeProvider});

  @override
  Widget build(BuildContext context) {
    // Un unique client API partagé (porteur du token JWT), puis un service typé
    // par ressource. L'AuthProvider alimente le token et l'entreprise active.
    final api = ApiService();
    final authService = AuthService(api);

    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: api),
        ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(api, authService),
        ),
        Provider<AuthService>.value(value: authService),
        Provider<ArticleService>(create: (_) => ArticleService(api)),
        Provider<CategorieService>(create: (_) => CategorieService(api)),
        Provider<EntrepotService>(create: (_) => EntrepotService(api)),
        Provider<StockService>(create: (_) => StockService(api)),
        Provider<MouvementService>(create: (_) => MouvementService(api)),
        Provider<InventaireService>(create: (_) => InventaireService(api)),
        Provider<AlerteService>(create: (_) => AlerteService(api)),
        Provider<PrevisionService>(create: (_) => PrevisionService(api)),
        Provider<RapportService>(create: (_) => RapportService(api)),
        Provider<EntrepriseService>(create: (_) => EntrepriseService(api)),
        Provider<UtilisateurService>(create: (_) => UtilisateurService(api)),
        Provider<AdminStatsService>(create: (_) => AdminStatsService(api)),
        Provider<DashboardService>(
          create: (_) => DashboardService(
            ArticleService(api),
            EntrepotService(api),
            StockService(api),
            AlerteService(api),
          ),
        ),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeP, _) => MaterialApp(
          title: 'Inventiq',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          // Observateur partagé : permet aux écrans de la coquille de se
          // rafraîchir au retour d'une route empilée (ex. compteur plateforme).
          navigatorObservers: [routeObserver],
          locale: localeP.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const AuthGate(),
        ),
      ),
    );
  }
}
