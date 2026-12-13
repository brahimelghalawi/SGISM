// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get language => 'اللغة';

  @override
  String get selectLanguage => 'اختر اللغة';

  @override
  String get navPrevisions => 'التنبؤات';

  @override
  String get previsionTitle => 'التنبؤ';

  @override
  String get previsionRiskSubtitle => 'أصناف معرّضة للخطر';

  @override
  String get previsionShowButton => 'عرض التنبؤ';

  @override
  String get noPrevisions => 'لا يوجد تنبؤ';

  @override
  String get noPrevisionsMessage => 'لا يوجد صنف لتحليله حاليًا.';

  @override
  String get previsionStockCurrent => 'المخزون الحالي';

  @override
  String get previsionDaysBeforeRupture => 'الأيام قبل النفاد';

  @override
  String previsionDaysUnit(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String get previsionRiskRupture => 'نفاد المخزون';

  @override
  String get previsionRiskImminent => 'نفاد وشيك';

  @override
  String get previsionRiskWatch => 'تحت المراقبة';

  @override
  String get previsionRiskOk => 'جيد';

  @override
  String get previsionRiskInsufficient => 'بيانات غير كافية';

  @override
  String get previsionConsoDaily => 'متوسط الاستهلاك / يوم';

  @override
  String get previsionConsoWeekly => 'متوسط الاستهلاك / أسبوع';

  @override
  String get previsionRuptureDate => 'تاريخ النفاد المقدَّر';

  @override
  String get previsionReapproSuggested => 'إعادة التموين المقترحة';

  @override
  String get previsionReliability => 'الموثوقية';

  @override
  String get previsionReliabilityLow => 'منخفضة';

  @override
  String get previsionReliabilityMedium => 'متوسطة';

  @override
  String get previsionReliabilityGood => 'جيدة';

  @override
  String get previsionLowReliabilityHint => 'السجل غير كافٍ لتنبؤ موثوق.';

  @override
  String get previsionConsoHistory => 'سجل الاستهلاك';

  @override
  String get previsionNoHistory => 'لا توجد بيانات كافية لرسم المخطط.';

  @override
  String previsionWindowDays(int days) {
    return 'نافذة التحليل: $days يومًا';
  }

  @override
  String get previsionChartUnitHint => 'الكمية المستهلكة في الأسبوع';

  @override
  String get navRapports => 'التقارير';

  @override
  String get rapportsTitle => 'التقارير';

  @override
  String get rapportsExportPdf => 'تصدير إلى PDF';

  @override
  String get rapportsExporting => 'جارٍ إنشاء ملف PDF…';

  @override
  String get rapportPeriod => 'الفترة';

  @override
  String rapportDaysShort(int days) {
    return '$days ي';
  }

  @override
  String get rapportEmptyTitle => 'لا توجد بيانات للتقرير';

  @override
  String get rapportEmptyMessage => 'ستظهر التقارير بمجرد توفر أصناف وحركات.';

  @override
  String get rapportNoData => 'لا توجد بيانات كافية لرسم هذا المخطط.';

  @override
  String get rapportTotal => 'الإجمالي';

  @override
  String get rapportSansCategorie => 'بدون فئة';

  @override
  String get rapportSectionSynthese => 'الملخص';

  @override
  String get rapportSectionMouvementsParJour => 'الحركات حسب اليوم';

  @override
  String get rapportSectionRepartitionType => 'التوزيع حسب النوع';

  @override
  String get rapportSectionTopArticles => 'أكثر الأصناف';

  @override
  String get rapportSectionValeurCategorie => 'القيمة حسب الفئة';

  @override
  String get rapportSectionReappro => 'بحاجة لإعادة التموين';

  @override
  String get rapportKpiArticles => 'الأصناف';

  @override
  String get rapportKpiValeurStock => 'قيمة المخزون';

  @override
  String get rapportKpiAlertesActives => 'التنبيهات النشطة';

  @override
  String get rapportKpiSousSeuil => 'أصناف تحت الحد';

  @override
  String get rapportKpiMouvements30j => 'الحركات (30 ي)';

  @override
  String get rapportKpiEntrepots => 'المستودعات';

  @override
  String get rapportEntrees => 'الإدخالات';

  @override
  String get rapportSorties => 'الإخراجات';

  @override
  String get rapportMouvementsParJourHint => 'الإدخالات والإخراجات خلال الفترة';

  @override
  String get rapportTopArticlesHint => 'الأصناف الأكثر إخراجًا خلال الفترة';

  @override
  String get rapportValeurCategorieHint => 'توزيع قيمة المخزون';

  @override
  String get rapportStatusRupture => 'نفاد المخزون';

  @override
  String get rapportStatusSousSeuil => 'تحت الحد';

  @override
  String get rapportNoReappro => 'لا يوجد صنف تحت الحد الأدنى.';

  @override
  String get rapportStock => 'المخزون';

  @override
  String get rapportSeuil => 'الحد';

  @override
  String get rapportManque => 'النقص';

  @override
  String get rapportPdfHeading => 'تقرير المخزون';

  @override
  String get rapportPdfEditionDate => 'تاريخ الإصدار';

  @override
  String get rapportPdfPeriod => 'فترة التحليل';

  @override
  String get rapportPdfColIndicateur => 'المؤشر';

  @override
  String get rapportPdfColValeur => 'القيمة';

  @override
  String get rapportPdfColArticle => 'الصنف';

  @override
  String get rapportPdfColCategorie => 'الفئة';

  @override
  String get rapportPdfColType => 'النوع';

  @override
  String get rapportPdfColNombre => 'العدد';

  @override
  String get rapportPdfColQuantite => 'الكمية';

  @override
  String get rapportPdfColDate => 'التاريخ';

  @override
  String get rapportPdfFooter => 'تم الإنشاء بواسطة Inventiq';

  @override
  String get navDashboard => 'لوحة التحكم';

  @override
  String get navDashboardShort => 'الرئيسية';

  @override
  String get navArticles => 'المنتجات';

  @override
  String get navMouvements => 'حركات المخزون';

  @override
  String get navMouvementsShort => 'الحركات';

  @override
  String get navAlertes => 'التنبيهات';

  @override
  String get navEntrepots => 'المستودعات';

  @override
  String get navCategories => 'الفئات';

  @override
  String get navUtilisateurs => 'المستخدمون';

  @override
  String get navEntreprises => 'المؤسسات';

  @override
  String get navPlatformDashboard => 'لوحة تحكم المنصة';

  @override
  String get navPlatformDashboardShort => 'المنصة';

  @override
  String get platformScope => 'إدارة المنصة';

  @override
  String get platformOverview => 'نظرة عامة على المنصة';

  @override
  String get platformManagement => 'إدارة المنصة';

  @override
  String get indicatorEntreprises => 'المؤسسات';

  @override
  String get indicatorEntreprisesActives => 'المؤسسات النشطة';

  @override
  String get indicatorUtilisateurs => 'المستخدمون';

  @override
  String get shortcutManageEntreprises => 'إدارة المؤسسات';

  @override
  String get shortcutManageEntreprisesSub => 'إنشاء أو تفعيل أو تعطيل';

  @override
  String get shortcutManageUsers => 'إدارة المستخدمين';

  @override
  String get shortcutManageUsersSub => 'إنشاء حسابات المسؤولين';

  @override
  String get sectionConfiguration => 'الإعدادات';

  @override
  String get sectionAdministration => 'الإدارة';

  @override
  String get drawerLogout => 'تسجيل الخروج';

  @override
  String get appVersion => 'الإصدار 1.0.0';

  @override
  String get defaultUser => 'مستخدم';

  @override
  String get allEntreprises => 'كل المؤسسات';

  @override
  String entrepriseNumber(Object id) {
    return 'المؤسسة رقم $id';
  }

  @override
  String get activeEntreprise => 'المؤسسة النشطة';

  @override
  String get loginSubtitle => 'سجّل الدخول إلى حسابك';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get emailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get emailInvalid => 'بريد إلكتروني غير صالح.';

  @override
  String get passwordRequired => 'أدخل كلمة المرور.';

  @override
  String get loginErrorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get loginErrorEntrepriseDisabled =>
      'المؤسسة معطّلة. يرجى الاتصال بالمسؤول.';

  @override
  String loginErrorServerUnreachable(String url) {
    return 'تعذّر الوصول إلى الخادم على $url. تحقق من شبكة WiFi وعنوان IP للحاسوب.';
  }

  @override
  String get loginErrorGeneric => 'فشل تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get appTagline => 'إدارة ذكية لمخزونك، أينما كنت.';

  @override
  String get refresh => 'تحديث';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get shortcuts => 'اختصارات';

  @override
  String get latestAlerts => 'أحدث التنبيهات';

  @override
  String get shortcutNewArticle => 'منتج جديد';

  @override
  String get shortcutNewArticleSub => 'إضافة منتج إلى الكتالوج';

  @override
  String get shortcutNewMouvement => 'تسجيل حركة';

  @override
  String get shortcutNewMouvementSub => 'إدخال أو إخراج من المخزون';

  @override
  String get shortcutCategories => 'إدارة الفئات';

  @override
  String get shortcutCategoriesSub => 'تنظيم الكتالوج';

  @override
  String get indicatorArticles => 'المنتجات';

  @override
  String get indicatorAlertsActive => 'التنبيهات الحالية';

  @override
  String get indicatorEntrepots => 'المستودعات';

  @override
  String get indicatorEstimatedValue => 'القيمة التقديرية';

  @override
  String get noAlertsHint => 'لا توجد تنبيهات. كل شيء تحت السيطرة.';

  @override
  String get alertFallbackTitle => 'تنبيه';

  @override
  String get articleFab => 'منتج';

  @override
  String get searchArticleHint => 'ابحث عن منتج…';

  @override
  String get search => 'بحث';

  @override
  String get searchMouvementHint => 'ابحث عن حركة…';

  @override
  String get searchAlerteHint => 'ابحث عن تنبيه…';

  @override
  String get searchEntrepriseHint => 'ابحث عن مؤسسة…';

  @override
  String get searchUserHint => 'ابحث عن مستخدم…';

  @override
  String get noResultsGeneric => 'لا يوجد عنصر يطابق بحثك.';

  @override
  String get phoneExactly8 => 'يجب أن يحتوي الرقم على 8 أرقام بالضبط.';

  @override
  String get phoneFormat234 =>
      'يجب أن يتكوّن الرقم من 8 أرقام ويبدأ بـ 2 أو 3 أو 4.';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String noResultsMessage(String query) {
    return 'لا يوجد منتج يطابق « $query ».';
  }

  @override
  String get noArticles => 'لا توجد منتجات';

  @override
  String get noArticlesEditable => 'ابدأ بإضافة أول منتج لك.';

  @override
  String get noArticlesReadonly => 'لا توجد منتجات للعرض.';

  @override
  String get addArticle => 'إضافة منتج';

  @override
  String refPrefix(String ref) {
    return 'مرجع $ref';
  }

  @override
  String get noCategory => 'بدون فئة';

  @override
  String get stockLow => 'مخزون منخفض';

  @override
  String stockCount(Object count) {
    return 'المخزون $count';
  }

  @override
  String get articleDetailTitle => 'تفاصيل المنتج';

  @override
  String get deleteArticleTitle => 'حذف المنتج؟';

  @override
  String deleteArticleMessage(String name) {
    return 'هذا الإجراء لا يمكن التراجع عنه.\nسيتم حذف « $name ».';
  }

  @override
  String get articleDeleted => 'تم حذف المنتج.';

  @override
  String get noReference => 'بدون مرجع';

  @override
  String get stockTotal => 'إجمالي المخزون';

  @override
  String get seuilMinShort => 'الحد الأدنى';

  @override
  String get stockBelowThreshold => 'المخزون عند الحد الأدنى أو دونه.';

  @override
  String get informations => 'المعلومات';

  @override
  String get fieldCategory => 'الفئة';

  @override
  String get fieldUnit => 'الوحدة';

  @override
  String get fieldBarcode => 'الباركود';

  @override
  String get fieldDescription => 'الوصف';

  @override
  String get stockByWarehouse => 'المخزون حسب المستودع';

  @override
  String get noStockForArticle => 'لا يوجد مخزون مسجّل لهذا المنتج.';

  @override
  String entrepotNumber(Object id) {
    return 'المستودع رقم $id';
  }

  @override
  String get modify => 'تعديل';

  @override
  String get actions => 'إجراءات';

  @override
  String get activate => 'تفعيل';

  @override
  String get deactivate => 'تعطيل';

  @override
  String get myProfile => 'ملفي الشخصي';

  @override
  String get editMyProfile => 'تعديل ملفي الشخصي';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي';

  @override
  String get delete => 'حذف';

  @override
  String get newArticle => 'منتج جديد';

  @override
  String get editArticle => 'تعديل المنتج';

  @override
  String get selectWarehouseForArticle => 'اختر مستودعًا للمنتج.';

  @override
  String get articleUpdated => 'تم تحديث المنتج.';

  @override
  String get articleCreated => 'تم إنشاء المنتج.';

  @override
  String get fieldDesignationRequired => 'التسمية *';

  @override
  String get designationHint => 'مثال: إسمنت 50 كغ';

  @override
  String get designationRequiredError => 'التسمية إلزامية';

  @override
  String get fieldReference => 'المرجع';

  @override
  String get referenceHint => 'مثال: ART-001';

  @override
  String get fieldPrixUnitaire => 'سعر الوحدة';

  @override
  String get prixHint => '0.00';

  @override
  String get invalidNumber => 'رقم غير صالح';

  @override
  String get mustBePositive => 'يجب أن يكون موجبًا';

  @override
  String get seuilHint => '0';

  @override
  String get invalidInteger => 'عدد صحيح غير صالح';

  @override
  String get uniteHint => 'مثال: قطعة، كغ، لتر';

  @override
  String get selectCategorie => 'اختر فئة';

  @override
  String get optionNone => 'بدون';

  @override
  String get fieldEntreprise => 'المؤسسة';

  @override
  String get selectEntreprise => 'اختر مؤسسة';

  @override
  String get fieldEntrepotRequired => 'المستودع *';

  @override
  String get selectEntrepot => 'اختر مستودعًا';

  @override
  String get entrepotRequired => 'المستودع إلزامي';

  @override
  String get fieldQuantiteInitiale => 'الكمية الأولية';

  @override
  String get codeBarreHint => 'مثال: 6112000123456';

  @override
  String get fieldImageUrl => 'رابط الصورة';

  @override
  String get imageUrlHint => 'https://…';

  @override
  String get descriptionHint => 'ملاحظات، خصائص…';

  @override
  String get save => 'حفظ';

  @override
  String get create => 'إنشاء';

  @override
  String get mouvementFab => 'حركة';

  @override
  String get noMouvement => 'لا توجد حركات';

  @override
  String get noMouvementMessage => 'سجّل أول إدخال أو إخراج للمخزون.';

  @override
  String get newMouvementButton => 'حركة جديدة';

  @override
  String articleNumber(Object id) {
    return 'المنتج رقم $id';
  }

  @override
  String get typeEntree => 'إدخال';

  @override
  String get typeSortie => 'إخراج';

  @override
  String get typeTransfert => 'تحويل';

  @override
  String get typeAjustement => 'تعديل';

  @override
  String get newMouvementTitle => 'حركة جديدة';

  @override
  String get selectArticleError => 'اختر منتجًا.';

  @override
  String get mouvementSaved => 'تم تسجيل الحركة.';

  @override
  String get typeMouvement => 'نوع الحركة';

  @override
  String get fieldArticleRequired => 'المنتج *';

  @override
  String get articleRequired => 'المنتج إلزامي';

  @override
  String get fieldQuantiteRequired => 'الكمية *';

  @override
  String get quantiteRequired => 'الكمية إلزامية';

  @override
  String get mustBeGreaterThanZero => 'يجب أن تكون أكبر من 0';

  @override
  String get fieldDate => 'التاريخ';

  @override
  String get fieldMotif => 'السبب';

  @override
  String get motifHint => 'مثال: استلام من مورّد، بيع…';

  @override
  String get saveMouvement => 'تسجيل الحركة';

  @override
  String get selectArticleHint => 'اختر منتجًا';

  @override
  String get fieldEntrepotSource => 'المستودع المصدر *';

  @override
  String get fieldEntrepotDestination => 'مستودع الوجهة *';

  @override
  String get entrepotDestinationRequired => 'مستودع الوجهة إلزامي';

  @override
  String get sourceDestinationSame => 'يجب أن يكون المصدر والوجهة مختلفين.';

  @override
  String get fieldQuantiteTransfert => 'الكمية المراد نقلها *';

  @override
  String get fieldQuantiteAjustement =>
      'الكمية الجديدة (القيمة الفعلية المعاينة) *';

  @override
  String get ajustementHelp =>
      'أدخل المخزون الفعلي المعاين: سيحل محل الكمية الحالية (وليس إضافة أو خصمًا).';

  @override
  String get alerteDeleted => 'تم حذف التنبيه.';

  @override
  String get markAsRead => 'تعليم كمقروء';

  @override
  String get alerteMarkedAsRead => 'تم تعليم التنبيه كمقروء.';

  @override
  String get noAlerte => 'لا توجد تنبيهات';

  @override
  String get noAlerteMessage => 'جميع المخزونات فوق الحد الأدنى.';

  @override
  String get statutNonLue => 'غير مقروء';

  @override
  String get statutLue => 'مقروء';

  @override
  String get entrepotFab => 'مستودع';

  @override
  String get entrepotDeleted => 'تم حذف المستودع.';

  @override
  String get noEntrepot => 'لا توجد مستودعات';

  @override
  String get noEntrepotMessage => 'أضف أول موقع تخزين.';

  @override
  String get add => 'إضافة';

  @override
  String respPrefix(String name) {
    return 'المسؤول $name';
  }

  @override
  String get newEntrepot => 'مستودع جديد';

  @override
  String get editEntrepot => 'تعديل المستودع';

  @override
  String get entrepotUpdated => 'تم تحديث المستودع.';

  @override
  String get entrepotCreated => 'تم إنشاء المستودع.';

  @override
  String get fieldNomRequired => 'الاسم *';

  @override
  String get nomRequired => 'الاسم إلزامي';

  @override
  String get fieldAdresse => 'العنوان';

  @override
  String get fieldResponsable => 'المسؤول';

  @override
  String get selectHint => 'اختر';

  @override
  String get categorieFab => 'فئة';

  @override
  String get categorieDeleted => 'تم حذف الفئة.';

  @override
  String get noCategorie => 'لا توجد فئات';

  @override
  String get noCategorieMessage => 'أنشئ أول فئة لتنظيم منتجاتك.';

  @override
  String get newCategorie => 'فئة جديدة';

  @override
  String get editCategorie => 'تعديل الفئة';

  @override
  String get categorieUpdated => 'تم تحديث الفئة.';

  @override
  String get categorieCreated => 'تم إنشاء الفئة.';

  @override
  String get userFab => 'مستخدم';

  @override
  String get adminFab => 'مدير';

  @override
  String get newAdmin => 'مدير جديد';

  @override
  String get userDeleted => 'تم حذف المستخدم.';

  @override
  String get cannotDeleteUserHistory =>
      'يتعذّر الحذف: لهذا المستخدم سجلّ حركات أو جرد.';

  @override
  String get cannotDeleteLastAdmin => 'يتعذّر حذف آخر مدير في المؤسسة.';

  @override
  String get noUser => 'لا يوجد مستخدمون';

  @override
  String get noUserMessage => 'أضف أول مستخدم.';

  @override
  String get inactif => 'غير نشط';

  @override
  String get newUser => 'مستخدم جديد';

  @override
  String get userCreated => 'تم إنشاء المستخدم.';

  @override
  String get fieldNom => 'الاسم';

  @override
  String get nomRequiredShort => 'الاسم مطلوب.';

  @override
  String get fieldPrenom => 'الاسم الشخصي';

  @override
  String get emailRequiredShort => 'البريد الإلكتروني مطلوب.';

  @override
  String get passwordMin => '4 أحرف على الأقل.';

  @override
  String get fieldRole => 'الدور';

  @override
  String get chooseEntreprise => 'اختر مؤسسة.';

  @override
  String get roleSuperAdmin => 'مدير عام';

  @override
  String get roleAdmin => 'مدير';

  @override
  String get roleGestionnaire => 'مسيّر';

  @override
  String get roleMagasinier => 'أمين مخزن';

  @override
  String get roleDecideur => 'متخذ القرار';

  @override
  String get entrepriseFab => 'مؤسسة';

  @override
  String get noEntreprise => 'لا توجد مؤسسات';

  @override
  String get noEntrepriseMessage => 'أنشئ أول مؤسسة.';

  @override
  String get statutActive => 'نشطة';

  @override
  String get statutInactive => 'غير نشطة';

  @override
  String get newEntreprise => 'مؤسسة جديدة';

  @override
  String get entrepriseCreated => 'تم إنشاء المؤسسة.';

  @override
  String get entrepriseDeleted => 'تم حذف المؤسسة.';

  @override
  String get deleteEntreprise => 'حذف المؤسسة';

  @override
  String get deleteEntrepriseTitle => 'حذف المؤسسة؟';

  @override
  String deleteEntrepriseWarning(String name) {
    return 'هذا الإجراء لا يمكن التراجع عنه. سيتم حذف جميع بيانات «$name» (المستخدمون، المنتجات، الحركات، المخزون…) نهائيًا.';
  }

  @override
  String get deleteEntrepriseConfirmPrompt =>
      'للتأكيد، اكتب اسم المؤسسة بالضبط:';

  @override
  String get deleteEntrepriseConfirmHint => 'اسم المؤسسة';

  @override
  String get fieldTelephone => 'الهاتف';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get errorTitle => 'عذرًا، تعذّر الاتصال';

  @override
  String errorUnexpected(Object error) {
    return 'حدث خطأ غير متوقع.\n$error';
  }

  @override
  String get noDataReceived => 'لم يتم استلام أي بيانات.';

  @override
  String get genericError => 'حدث خطأ.';

  @override
  String get confirmDeleteTitle => 'حذف؟';

  @override
  String confirmDeleteMessage(String name) {
    return 'سيتم حذف « $name » نهائيًا.';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String apiServerUnreachable(String url) {
    return 'تعذّر الوصول إلى الخادم.\n\nالأسباب المحتملة:\n• الخادم غير مُشغّل على الحاسوب.\n• الهاتف والحاسوب ليسا على نفس شبكة WiFi.\n• تغيّر عنوان الخادم (IP الحاسوب).\n\nالخادم المستهدف: $url';
  }

  @override
  String get apiBadRequest => 'طلب غير صالح. تحقق من الحقول المُدخلة.';

  @override
  String get apiUnauthorized => 'وصول غير مصرّح به.';

  @override
  String get apiNotFound => 'المورد غير موجود.';

  @override
  String get apiServerError => 'خطأ داخلي في الخادم.';

  @override
  String get navInventaires => 'الجرد';

  @override
  String get newInventaire => 'جرد جديد';

  @override
  String get noInventaire => 'لا يوجد جرد';

  @override
  String get noInventaireMessage => 'ابدأ أول جرد لعدّ مخزونك.';

  @override
  String get statutEnCours => 'قيد التنفيذ';

  @override
  String get statutCloture => 'مُقفل';

  @override
  String get startInventaireTitle => 'بدء جرد';

  @override
  String get selectEntrepotToCount => 'اختر المستودع المراد جرده';

  @override
  String get inventaireStarted => 'تم بدء الجرد.';

  @override
  String get inventaireDetailTitle => 'عدّ الجرد';

  @override
  String get quantiteTheorique => 'الكمية النظرية';

  @override
  String get quantitePhysique => 'الكمية الفعلية';

  @override
  String get ecartLabel => 'الفرق';

  @override
  String get theoriqueShort => 'نظري';

  @override
  String get physiqueShort => 'فعلي';

  @override
  String get countSaved => 'تم حفظ العدّ.';

  @override
  String get recapLignes => 'السطور';

  @override
  String get recapEcarts => 'الفروقات';

  @override
  String get scan => 'مسح';

  @override
  String get scanArticle => 'مسح منتج';

  @override
  String get closeInventaire => 'إقفال الجرد';

  @override
  String get closeInventaireConfirmTitle => 'إقفال الجرد؟';

  @override
  String get closeInventaireConfirmMessage =>
      'سيتم تطبيق تسويات المخزون ولن يمكن تعديل الجرد بعد ذلك.';

  @override
  String get confirm => 'تأكيد';

  @override
  String get inventaireClosed => 'تم إقفال الجرد.';

  @override
  String get clotureResumeTitle => 'ملخص الإقفال';

  @override
  String resumeLignesComptees(Object counted, Object total) {
    return 'السطور المعدودة: $counted من $total';
  }

  @override
  String resumeEcartsCount(Object count) {
    return 'الفروقات المسجّلة: $count';
  }

  @override
  String resumeAjustementsCount(Object count) {
    return 'التسويات المطبّقة: $count';
  }

  @override
  String get readOnlyInventaire => 'الجرد مُقفل — للقراءة فقط.';

  @override
  String get closeDialog => 'إغلاق';

  @override
  String get emptyLignes => 'لا توجد سطور في هذا الجرد.';

  @override
  String get addArticleToInventaire => 'إضافة المنتج';

  @override
  String addArticleQuestion(String name) {
    return 'المنتج «$name» غير موجود في الجرد. هل تريد إضافته؟';
  }

  @override
  String get articleAdded => 'تمت إضافة المنتج إلى الجرد.';

  @override
  String get enterPhysicalQuantity => 'أدخل الكمية الفعلية';

  @override
  String get scannerTitle => 'مسح منتج';

  @override
  String get scannerHint => 'ضع الباركود داخل الإطار';

  @override
  String get manualEntry => 'إدخال يدوي';

  @override
  String get enterCodeManually => 'أدخل الرمز';

  @override
  String get cameraPermissionDenied => 'تم رفض إذن الكاميرا';

  @override
  String get cameraPermissionDeniedMessage =>
      'اسمح بالوصول إلى الكاميرا للمسح، أو استخدم الإدخال اليدوي.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get cameraError => 'تعذّر فتح الكاميرا.';

  @override
  String get articleNotFound => 'المنتج غير موجود';

  @override
  String articleNotFoundForCode(String code) {
    return 'لا يوجد منتج يطابق الرمز «$code».';
  }

  @override
  String get validate => 'تأكيد';

  @override
  String get toggleTorch => 'المصباح';

  @override
  String get showQr => 'عرض رمز QR';

  @override
  String get noCodeForQr => 'لا يوجد رمز متاح لإنشاء QR.';

  @override
  String get exportLabel => 'تصدير';

  @override
  String get printLabel => 'طباعة';

  @override
  String get editEntreprise => 'تعديل المؤسسة';

  @override
  String get entrepriseUpdated => 'تم تحديث المؤسسة.';

  @override
  String get entrepriseActiveToggle => 'المؤسسة نشطة';

  @override
  String get editUser => 'تعديل المستخدم';

  @override
  String get userUpdated => 'تم تحديث المستخدم.';

  @override
  String get passwordOptionalHint =>
      'اتركه فارغًا للحفاظ على كلمة المرور الحالية';

  @override
  String get filtersTitle => 'عوامل التصفية';

  @override
  String get filterReset => 'إعادة تعيين';

  @override
  String get filterApply => 'تطبيق';

  @override
  String get filterPeriod => 'الفترة';

  @override
  String get filterPeriodToday => 'اليوم';

  @override
  String get filterPeriod7Days => '7 أيام';

  @override
  String get filterPeriod30Days => '30 يومًا';

  @override
  String get filterPeriodAll => 'الكل';

  @override
  String get filterPeriodCustom => 'مخصص';

  @override
  String get filterChooseDateRange => 'اختر نطاق تواريخ';

  @override
  String get filterArticle => 'المنتج';

  @override
  String get filterArticleAll => 'كل المنتجات';

  @override
  String get filterEntrepot => 'المستودع';

  @override
  String get filterEntrepotAll => 'كل المستودعات';

  @override
  String get filterCategoryAll => 'كل الفئات';

  @override
  String get filterStockStatus => 'حالة المخزون';

  @override
  String get filterStockStatusAll => 'الكل';

  @override
  String get filterStockStatusOk => 'مخزون جيد';
}
