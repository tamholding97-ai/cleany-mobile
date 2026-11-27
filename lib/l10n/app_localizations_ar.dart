// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Cleany';

  @override
  String get notFoundGoHome => 'العودة إلى الرئيسية';

  @override
  String get cancel => 'إلغاء';

  @override
  String get errorForbidden => 'ليس لديك صلاحية للوصول إلى هذا.';

  @override
  String get errorHint => 'يرجى المحاولة مرة أخرى بعد قليل.';

  @override
  String get errorNotFound => 'لم نتمكن من العثور على ما تبحث عنه.';

  @override
  String get errorServer => 'يواجه الخادم مشكلة. يرجى المحاولة بعد قليل.';

  @override
  String get errorTooManyRequests =>
      'محاولات كثيرة. يرجى الانتظار قليلًا ثم المحاولة مرة أخرى.';

  @override
  String get errorUnauthorized => 'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get loadMoreFailed => 'تعذّر تحميل المزيد';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get noInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get noInternetHint => 'تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get notFoundBody => 'قد يكون الرابط قديمًا أو غير صحيح.';

  @override
  String get notFoundTitle => 'الصفحة غير موجودة';

  @override
  String get ok => 'موافق';

  @override
  String get requestTimedOut => 'انتهت مهلة الطلب. حاول مرة أخرى.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get somethingWentWrong => 'حدث خطأ ما';

  @override
  String get toastErrorTitle => 'خطأ';

  @override
  String get toastInfoTitle => 'معلومة';

  @override
  String get toastSuccessTitle => 'تم بنجاح';

  @override
  String get toastWarningTitle => 'تنبيه';

  @override
  String get back => 'رجوع';

  @override
  String get close => 'إغلاق';

  @override
  String get now => 'الآن';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غدًا';

  @override
  String get yesterday => 'أمس';

  @override
  String get earlier => 'سابقًا';

  @override
  String get justNow => 'الآن';

  @override
  String minAgo(Object n) {
    return 'قبل $n د';
  }

  @override
  String hAgo(Object n) {
    return 'قبل $n س';
  }

  @override
  String get todayShort => 'اليوم';

  @override
  String get optional => 'اختياري';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get details => 'التفاصيل';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String visitNofM(int n, int total) {
    return '$n من $total';
  }

  @override
  String visitDeckSem(int n, int total, String title, String date) {
    return 'الزيارة $n من $total، $title، $date';
  }

  @override
  String get change => 'تغيير';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get remove => 'إزالة';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get and => 'و';

  @override
  String get andJoin => ' و';

  @override
  String get or => 'أو';

  @override
  String get comma => '،';

  @override
  String get listSep => '، ';

  @override
  String get andLast => ' و';

  @override
  String get yourTeam => 'فريقك';

  @override
  String get you => 'أنت';

  @override
  String get total => 'الإجمالي';

  @override
  String get date => 'التاريخ';

  @override
  String get status => 'الحالة';

  @override
  String get language => 'اللغة';

  @override
  String get tagline => 'بيئة أنظف.. لحياة أفضل';

  @override
  String get terms => 'شروط الخدمة';

  @override
  String get privacy => 'سياسة الخصوصية';

  @override
  String get notFound => 'لم نعثر على هذه الصفحة.';

  @override
  String get hoursUnit => 'ساعات';

  @override
  String get jobs => 'مهام';

  @override
  String starsLabel(Object n) {
    return '$n من 5 نجوم';
  }

  @override
  String get rateLabel => 'تقييمك';

  @override
  String otpDigit(Object n) {
    return 'الرقم $n';
  }

  @override
  String get decrease => 'إنقاص';

  @override
  String get increase => 'زيادة';

  @override
  String stepOf(Object n, Object total) {
    return 'الخطوة $n من $total';
  }

  @override
  String stepN(Object n, Object total) {
    return '$n/$total';
  }

  @override
  String get mainNav => 'التنقل الرئيسي';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabBookings => 'حجوزاتي';

  @override
  String get tabUpdates => 'التحديثات';

  @override
  String get tabProfile => 'حسابي';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutConfirmT => 'تسجيل الخروج؟';

  @override
  String get signOutConfirmB =>
      'ستحتاج إلى رقم جوالك وكلمة المرور لتسجيل الدخول مرة أخرى.';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get signedInToast => 'تم تسجيل الدخول';

  @override
  String get bookCleaning => 'احجز تنظيفًا';

  @override
  String get book => 'احجز';

  @override
  String get bookNow => 'احجز الآن';

  @override
  String get bookAgain => 'احجز مجددًا';

  @override
  String get rebook => 'أعد الحجز';

  @override
  String get helpCenter => 'مركز المساعدة';

  @override
  String get markAllRead => 'تحديد الكل كمقروء';

  @override
  String get unread => 'غير مقروء';

  @override
  String get demoResetDone => 'تمت إعادة ضبط البيانات التجريبية';

  @override
  String get resetDemo => 'إعادة ضبط العرض';

  @override
  String get goodMorning => 'صباح الخير';

  @override
  String get goodAfternoon => 'مساء الخير';

  @override
  String get goodEvening => 'مساء الخير';

  @override
  String rateHr(Object v) {
    return '$v/ساعة';
  }

  @override
  String minHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'الحد الأدنى $n ساعة',
      few: 'الحد الأدنى $n ساعات',
      two: 'الحد الأدنى ساعتان',
      one: 'الحد الأدنى ساعة واحدة',
      zero: 'الحد الأدنى $n ساعات',
    );
    return '$_temp0';
  }

  @override
  String get copyRef => 'نسخ رقم الحجز';

  @override
  String get checklist => 'قائمة المهام';

  @override
  String get paidOnline => 'مدفوع إلكترونيًا';

  @override
  String get accessEntry => 'الدخول والوصول';

  @override
  String get specialRequests => 'طلبات خاصة';

  @override
  String get reportProblem => 'الإبلاغ عن مشكلة';

  @override
  String get reportIssue => 'الإبلاغ عن مشكلة';

  @override
  String get friday => 'الجمعة';

  @override
  String plateZ(Object v) {
    return 'منطقة $v';
  }

  @override
  String plateS(Object v) {
    return 'شارع $v';
  }

  @override
  String plateB(Object v) {
    return 'مبنى $v';
  }

  @override
  String plateLine(Object z, Object s, Object b) {
    return 'منطقة $z · شارع $s · مبنى $b';
  }

  @override
  String unitShort(Object u) {
    return 'وحدة $u';
  }

  @override
  String floorShort(Object f) {
    return 'طابق $f';
  }

  @override
  String get addrHome => 'المنزل';

  @override
  String get addrWork => 'العمل';

  @override
  String get addrOffice => 'المكتب';

  @override
  String get addrOther => 'أخرى';

  @override
  String get addAddress => 'إضافة عنوان جديد';

  @override
  String get address => 'العنوان';

  @override
  String get stPending => 'بانتظار التأكيد';

  @override
  String get stConfirmed => 'مؤكد';

  @override
  String get stAssigned => 'تم التعيين';

  @override
  String get stInProgress => 'قيد التنفيذ';

  @override
  String get stCompleted => 'مكتمل';

  @override
  String get stCancelled => 'ملغي';

  @override
  String get stUnable => 'تعذّر التنفيذ';

  @override
  String get stPendingDone => 'تم استلام الحجز';

  @override
  String stConfirmedDone(Object company) {
    return 'أكدت $company الحجز';
  }

  @override
  String get stConfirmedNext => 'التأكيد';

  @override
  String get stAssignedDone => 'تم تعيين الفريق';

  @override
  String get stAssignedNext => 'تعيين الفريق';

  @override
  String get stInProgressDone => 'بدأ التنظيف';

  @override
  String get stInProgressNext => 'التنظيف';

  @override
  String get stCompletedDone => 'اكتمل التنظيف';

  @override
  String get stCompletedNext => 'الإنجاز';

  @override
  String stDescPending(Object company) {
    return 'أُرسل الطلب إلى $company';
  }

  @override
  String stDescConfirmed(Object company) {
    return 'تتحقق $company من الموعد وتؤكده';
  }

  @override
  String get stDescAssigned => 'نختار فريقًا مدرّبًا لزيارتك';

  @override
  String get stDescInProgress => 'يسجّل الفريق وصوله ويبدأ العمل';

  @override
  String get stDescCompleted => 'تسليم قائمة المهام وإصدار الإيصال';

  @override
  String get stLongPending => 'استلمنا حجزك وسنؤكده قريبًا.';

  @override
  String get stLongConfirmed => 'تم تأكيد حجزك، ونعمل الآن على تعيين فريقك.';

  @override
  String get stLongInProgress => 'التنظيف جارٍ الآن.';

  @override
  String get stLongCompleted => 'اكتمل العمل. شكرًا لاختيارك كليني.';

  @override
  String get stLongCancelled => 'تم إلغاء هذا الحجز.';

  @override
  String get stLongUnable =>
      'تعذّر توفير فريق في هذا الموعد، ولا يوجد ما تدفعه.';

  @override
  String get payPaid => 'مدفوع';

  @override
  String get payDue => 'مستحق';

  @override
  String get payCollected => 'تم التحصيل';

  @override
  String get payOutstanding => 'غير مسدَّد';

  @override
  String get payRefundPending => 'الاسترداد جارٍ';

  @override
  String get payRefunded => 'مُسترد';

  @override
  String get payPartiallyRefunded => 'مُسترد جزئيًا';

  @override
  String get payVoid => 'بدون رسوم';

  @override
  String get errGeneric => 'حدث خطأ ما. يُرجى المحاولة مرة أخرى.';

  @override
  String get errName => 'أدخل اسمك الكامل.';

  @override
  String get errPhone => 'أدخل رقم جوال قطري من 8 أرقام.';

  @override
  String get errPhoneTaken =>
      'هذا الرقم مرتبط بحساب، سجّل الدخول بدلًا من ذلك.';

  @override
  String get errEmail => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get errEmailTaken => 'هذا البريد مستخدم بالفعل.';

  @override
  String get errPassword =>
      'استخدم من 8 إلى 72 حرفًا تتضمن حرفًا كبيرًا وحرفًا صغيرًا ورقمًا ورمزًا.';

  @override
  String get errPasswordEmpty => 'أدخل كلمة المرور.';

  @override
  String get errBadCredentials =>
      'رقم الجوال وكلمة المرور غير متطابقين. تحقق منهما وحاول مجددًا.';

  @override
  String get errBadCode => 'الرمز غير صحيح. تحقق من الرسالة وحاول مجددًا.';

  @override
  String errTooMany(Object s) {
    return 'محاولات كثيرة. حاول مجددًا بعد $s ثانية.';
  }

  @override
  String get errNoAccount =>
      'لا يوجد حساب بهذا الرقم بعد. أنشئ حسابًا خلال دقيقة.';

  @override
  String get errValidation => 'تحقق من الحقول المحددة.';

  @override
  String get errSignedOut => 'انتهت الجلسة. سجّل الدخول مجددًا.';

  @override
  String get errArea => 'اختر منطقتك.';

  @override
  String get errOutside => 'لا تغطي كليني هذه المنطقة بعد.';

  @override
  String get mobilePh => 'رقم جوال من 8 أرقام';

  @override
  String get errZone => 'أدخل رقم المنطقة.';

  @override
  String errTooLong(Object n) {
    return 'حتى $n حرفًا.';
  }

  @override
  String get errStreet => 'أدخل رقم الشارع.';

  @override
  String get errBuilding => 'أدخل رقم المبنى.';

  @override
  String get errUnit => 'أدخل رقم الوحدة أو الشقة.';

  @override
  String get errType => 'اختر واحدًا.';

  @override
  String get errShort => 'أضف بعض التفاصيل لنتمكن من المساعدة.';

  @override
  String get errFixFields => 'يُرجى تصحيح الحقول المحددة.';

  @override
  String get errPickAddress => 'اختر عنوانًا لهذه الزيارة.';

  @override
  String get errCannotCancel =>
      'لم يعد بالإمكان إلغاء هذا الحجز من التطبيق. تواصل مع الدعم.';

  @override
  String get errBadPassword => 'كلمة المرور الحالية غير صحيحة.';

  @override
  String get errStaffLogin => 'الرقم الوظيفي أو كلمة المرور غير صحيحة.';

  @override
  String get errNotVerified => 'تحقق من رقمك للمتابعة.';

  @override
  String get ob1E => 'اختر';

  @override
  String get ob1T => 'بيتك يستحق بداية منعشة.';

  @override
  String get ob1B =>
      'احجز تنظيفًا احترافيًا خلال دقيقة، دون مكالمات ورسائل لا تنتهي.';

  @override
  String get ob2E => 'حدّد الموعد';

  @override
  String get ob2T => 'اختر اليوم والوقت وعدد الساعات.';

  @override
  String get ob2B =>
      'احجز خدمة واحدة أو عدة خدمات في زيارة واحدة، واعرف السعر الكامل قبل التأكيد.';

  @override
  String get ob3E => 'استرخِ';

  @override
  String get ob3T => 'ادفع نقدًا وتابع كل زيارة.';

  @override
  String get ob3B =>
      'ادفع نقدًا عند انتهاء العمل، مع تحديثات من الحجز حتى الإنجاز.';

  @override
  String get continueGuest => 'المتابعة كضيف';

  @override
  String get signInAs => 'تسجيل الدخول بصفة';

  @override
  String get asCustomer => 'عميل';

  @override
  String get asTeam => 'فريق العمل';

  @override
  String get teamSignInBtn => 'الدخول إلى تطبيق الفريق';

  @override
  String get teamSignedIn => 'تم الدخول إلى تطبيق الفريق';

  @override
  String get agreePre => 'بالمتابعة فإنك توافق على';

  @override
  String get welcomeBack => 'أهلًا بعودتك';

  @override
  String get signInSub => 'سجّل الدخول برقم جوالك.';

  @override
  String get errBadCodeEmail =>
      'الرمز غير صحيح. تحقق من بريدك الإلكتروني وحاول مجددًا.';

  @override
  String get newHere => 'جديد في كليني؟';

  @override
  String get mobile => 'رقم الجوال';

  @override
  String get mobileHint => 'سنرسل لك رمزًا برسالة نصية للتحقق منه.';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordHint => '8 أحرف على الأقل: حروف كبيرة وصغيرة ورقم ورمز.';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get signInCode => 'الدخول برمز لمرة واحدة';

  @override
  String get demoAccount => 'حساب تجريبي';

  @override
  String get fillIn => 'تعبئة';

  @override
  String get createAccountT => 'أنشئ حسابك';

  @override
  String get createAccountSub =>
      'يستغرق دقيقة واحدة، ويمكنك الحجز مباشرة بعدها.';

  @override
  String get haveAccount => 'لديك حساب بالفعل؟';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get fullNamePh => 'كما تحب أن نخاطبك';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get welcomeToast => 'أهلًا بك في كليني';

  @override
  String get verifyT => 'تحقق من رقمك';

  @override
  String verifySub(Object phone) {
    return 'أدخل الرمز المكوّن من 6 أرقام الذي أرسلناه إلى $phone.';
  }

  @override
  String get verify => 'تحقق';

  @override
  String resendIn(Object s) {
    return 'إعادة إرسال الرمز بعد $s';
  }

  @override
  String get resend => 'إعادة إرسال الرمز';

  @override
  String get codeResent => 'تم إرسال رمز جديد';

  @override
  String get demoCode => 'الرمز التجريبي:';

  @override
  String get passwordUpdated => 'تم تحديث كلمة المرور';

  @override
  String get resetT => 'إعادة تعيين كلمة المرور';

  @override
  String get resetSub => 'أدخل رقم جوالك وسنرسل لك رمزًا برسالة نصية.';

  @override
  String resetSub2(Object phone) {
    return 'إذا كان الرقم $phone مرتبطًا بحساب، فالرمز في الطريق إليك.';
  }

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get code => 'الرمز';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get updatePassword => 'تحديث كلمة المرور';

  @override
  String get gateE => 'أنت تتصفح كضيف';

  @override
  String get gateTBook => 'سجّل الدخول للحجز';

  @override
  String get gateTRequest => 'سجّل الدخول لإرسال طلب';

  @override
  String get gateTBookings => 'سجّل الدخول لعرض حجوزاتك';

  @override
  String get gateTNotifications => 'سجّل الدخول لتصلك تحديثات الحجز';

  @override
  String get gateTProfile => 'سجّل الدخول إلى حسابك';

  @override
  String get gateTAddress => 'سجّل الدخول لحفظ العناوين';

  @override
  String get gateTCancel => 'سجّل الدخول لإدارة هذا الحجز';

  @override
  String get gateB =>
      'أنشئ حسابًا أو سجّل الدخول، وسنعيدك مباشرة إلى حيث كنت مع الاحتفاظ باختياراتك.';

  @override
  String get gate1 => 'احجز زيارات التنظيف والصيانة';

  @override
  String get gate2 => 'تابع كل زيارة من الحجز حتى الإنجاز';

  @override
  String get keepBrowsing => 'متابعة التصفح كضيف';

  @override
  String get guestName => 'ضيف';

  @override
  String get guestProfileB => 'سجّل الدخول للحجز ومتابعة زياراتك وحفظ عناوينك.';

  @override
  String get guestNotifsT => 'تصل تحديثات الحجز هنا';

  @override
  String get guestNotifsB =>
      'سجّل الدخول لتصلك التأكيدات وبيانات الفريق والتذكيرات لكل زيارة.';

  @override
  String get leaveGuest => 'العودة إلى شاشة الترحيب';

  @override
  String get legalPlaceholder =>
      'نص مبدئي للمراجعة. ستنشر كليني الصيغة القانونية النهائية قبل الإطلاق.';

  @override
  String get terms1T => 'الحجوزات';

  @override
  String get terms1B =>
      'الحجز طلب إلى أن تؤكده كليني، ويظهر لك السعر والمدة والسياسة قبل التأكيد.';

  @override
  String get terms2T => 'الأسعار والدفع';

  @override
  String get terms2B =>
      'الأسعار بالساعة وبالريال القطري، ويمكن الدفع الآن إلكترونيًا بالبطاقة، أو لاحقًا بالبطاقة للفريق أو برابط دفع، أو نقدًا عند الاستلام.';

  @override
  String get terms3T => 'التعديل والإلغاء';

  @override
  String get terms3B =>
      'يمكن تغيير الموعد حتى 24 ساعة قبل البدء. ولا يمكن إلغاء خدمات كليني. ويُلغى حجز الشركة الشريكة فقط عندما تقبل الشركة طلبك، وإذا قُبل خلال 24 ساعة من البدء تُطبق رسوم بنسبة 50%.';

  @override
  String get terms4T => 'من ينفّذ العمل';

  @override
  String get terms4B =>
      'توظّف كليني فريقها وتدرّبه وتشرف عليه، أما الشركات الشريكة فتتحقق منها كليني وتتعاقد معها، وترسل كل شركة فريقها المدرَّب.';

  @override
  String get privacy1T => 'ما نجمعه';

  @override
  String get privacy1B =>
      'اسمك وبيانات التواصل والعناوين والحجوزات وحالة الدفع. وتبقى أرقام البطاقات لدى مزود الدفع.';

  @override
  String get privacy2T => 'من يطّلع عليها';

  @override
  String get privacy2B =>
      'لا يرى الفريق المكلّف إلا ما يلزم لزيارتك: الاسم الأول والعنوان وتعليمات الدخول ورقم التواصل.';

  @override
  String get privacy3T => 'مدة الاحتفاظ';

  @override
  String get privacy3B =>
      'نحتفظ بالسجلات للمدة التي يشترطها القانون ثم نحذفها.';

  @override
  String get privacy4T => 'خياراتك';

  @override
  String get privacy4B =>
      'غيّر إعدادات الإشعارات متى شئت، واطلب حذف حسابك من صفحة حسابك.';

  @override
  String get hero1 => 'بيتك يستحق';

  @override
  String get hero2 => 'بداية منعشة.';

  @override
  String get chk1 => 'فريق مدرّب';

  @override
  String get chk2 => 'مواعيد مرنة';

  @override
  String get chk3 => 'جودة موثوقة';

  @override
  String get yourAddresses => 'عناوينك';

  @override
  String get addressSelected => 'تم تحديث العنوان';

  @override
  String get nextClean => 'زيارتك القادمة';

  @override
  String teamAssigned(Object names) {
    return 'الفريق: $names';
  }

  @override
  String get nextAvailable => 'أقرب موعد متاح';

  @override
  String get naTitle => 'أقرب المواعيد المتاحة';

  @override
  String noneAvailable(Object n) {
    return 'لا توجد أوقات متاحة خلال الأيام $n القادمة';
  }

  @override
  String get noneAvailableShort => 'محجوز بالكامل';

  @override
  String get guestPill => 'تتصفح كضيف';

  @override
  String get guestPillB => 'سجّل الدخول للحجز';

  @override
  String howWas(Object svc) {
    return 'كيف كانت خدمة $svc؟';
  }

  @override
  String fromPrice(Object v) {
    return 'ابتداءً من $v';
  }

  @override
  String get recent => 'الأخيرة';

  @override
  String get history => 'السجل';

  @override
  String get beyondCleaning => 'أكثر من التنظيف';

  @override
  String get companyLine =>
      'كليني لإدارة المرافق ذ.م.م · إحدى شركات مجموعة تم القابضة';

  @override
  String get promoFirstE => 'عرض الترحيب';

  @override
  String promoFirstT(Object pct) {
    return 'خصم $pct% على حجزك الأول';
  }

  @override
  String get promoFirstB => 'يُطبَّق تلقائيًا عند الدفع.';

  @override
  String get promoMorningE => 'عرض الصباح';

  @override
  String promoMorningT(Object pct) {
    return 'خصم $pct% على مواعيد الصباح';
  }

  @override
  String get promoMorningB =>
      'اختر فترة الصباح من الأحد إلى الأربعاء، ويُطبَّق الخصم تلقائيًا.';

  @override
  String get bookMorning => 'احجز موعدًا صباحيًا';

  @override
  String get servicesT => 'الخدمات';

  @override
  String get servicesSub => 'خدمات التنظيف من كليني بأسعار بالساعة.';

  @override
  String get fAll => 'الكل';

  @override
  String get fHome => 'المنازل';

  @override
  String get fBusiness => 'الأعمال';

  @override
  String get maintenanceTeaser => 'المكيفات والسباكة والكهرباء والدهان والمزيد';

  @override
  String get perHourCleaner => 'للساعة لكل عاملة';

  @override
  String cleanersRange(Object n) {
    return 'من 1 إلى $n عاملات';
  }

  @override
  String get hoursDaily => 'متاح يوميًا من 8 ص إلى 8 م (الجمعة من 1 م)';

  @override
  String get aboutService => 'عن الخدمة';

  @override
  String get whatsIncluded => 'ما تشمله الخدمة';

  @override
  String get notIncluded => 'ما لا تشمله';

  @override
  String get goodToKnow => 'معلومات مفيدة';

  @override
  String get gtkSuppliesT => 'المستلزمات اختيارية';

  @override
  String gtkSuppliesB(Object v) {
    return 'استخدم مستلزماتك، أو اطلب من الفريق إحضار المنتجات والمعدات مقابل $v لكل ساعة عمل.';
  }

  @override
  String get gtkCancelT => 'تغيير الموعد';

  @override
  String gtkCancelB(Object h) {
    return 'غيّر الموعد مجانًا حتى $h ساعة قبل البدء.';
  }

  @override
  String get gtkMultiT => 'أضف خدمات أخرى إلى الزيارة نفسها';

  @override
  String gtkMultiB(Object n) {
    return 'احجز عدة خدمات من كليني معًا: فريق واحد وموعد واحد وإجمالي واحد، حتى $n ساعات.';
  }

  @override
  String get fromLabel => 'ابتداءً من';

  @override
  String get bookService => 'احجز هذه الخدمة';

  @override
  String get supportServices => 'الخدمات المساندة';

  @override
  String get quoteSent => 'تم إرسال الطلب، وسنتصل بك لترتيب المعاينة.';

  @override
  String quoteSheetSubCo(Object company) {
    return '$company · يزورك فني أولًا ثم عرض سعر';
  }

  @override
  String quoteSheetTN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'معاينة لـ$n خدمات',
      two: 'معاينة لخدمتين',
    );
    return '$_temp0';
  }

  @override
  String get quoteOneVisit =>
      'زيارة معاينة واحدة تشملها كلها، ثم يصلك عرض سعر واضح.';

  @override
  String get whenSuits => 'متى يناسبك؟';

  @override
  String get prefToday => 'اليوم';

  @override
  String get prefTomorrow => 'غدًا';

  @override
  String get prefWeek => 'هذا الأسبوع';

  @override
  String get prefFlexible => 'أي وقت';

  @override
  String get describeJob => 'صف المطلوب';

  @override
  String get describeJobPh => 'مثال: مكيف غرفة النوم يسرّب الماء';

  @override
  String get requestInspection => 'اطلب معاينة';

  @override
  String get businessService => 'تنظيف الأعمال';

  @override
  String get homeService => 'تنظيف المنازل';

  @override
  String bookTitle(Object svc) {
    return 'حجز $svc';
  }

  @override
  String get stepWhen => 'الموعد';

  @override
  String get stepWhere => 'العنوان';

  @override
  String get stepReview => 'المراجعة والدفع';

  @override
  String get pickServiceT => 'ماذا تريد أن تنظّف؟';

  @override
  String get pickServiceSub =>
      'اختر خدمة أو أكثر، فتُنفَّذ الخدمات المتعددة في زيارة واحدة.';

  @override
  String get pickOneService => 'اختر خدمة واحدة على الأقل';

  @override
  String continueNServices(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'المتابعة بـ$n خدمات',
      two: 'المتابعة بخدمتين',
    );
    return '$_temp0';
  }

  @override
  String oneVisitNote(Object n) {
    return 'ينفّذ فريق واحد كل الخدمات التي تختارها في زيارة واحدة حتى $n ساعات، بإجمالي واحد.';
  }

  @override
  String visitMaxNote(Object n) {
    return 'الزيارة الواحدة حتى $n ساعات، فاحجز الباقي في زيارة أخرى.';
  }

  @override
  String get oneVisitShort => 'زيارة واحدة';

  @override
  String get addServices => 'أضف خدمات';

  @override
  String get editServices => 'تعديل الخدمات';

  @override
  String servicesUpdated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n خدمات الآن في هذه الزيارة',
      two: 'خدمتان الآن في هذه الزيارة',
      one: 'خدمة واحدة الآن في هذه الزيارة',
    );
    return '$_temp0';
  }

  @override
  String get hoursEach => 'ساعات كل خدمة';

  @override
  String get visitLength => 'مدة الزيارة';

  @override
  String visitMax(Object n) {
    return 'حتى $n ساعات في الزيارة الواحدة';
  }

  @override
  String get cleanersVisit => 'عدد العاملات للزيارة كلها';

  @override
  String get noTimesBMulti =>
      'تقليل الساعات أو عدد العاملات قد يتيح مواعيد أكثر، أو احجز إحدى الخدمات في زيارة مستقلة.';

  @override
  String kvCalc(Object rate, Object h, Object c) {
    return '$rate × $h س × $c';
  }

  @override
  String get cleaningWord => 'التنظيف';

  @override
  String get totalVisit => 'إجمالي الزيارة';

  @override
  String get coErrTooLong =>
      'هذه الزيارة أطول من أن تكون حجزًا واحدًا. قلّل الساعات أو احجز زيارة أخرى.';

  @override
  String get coErrNotOffered => 'لم تعد هذه الشركة تقدّم إحدى هذه الخدمات.';

  @override
  String rateHrCleaner(Object v) {
    return '$v للساعة لكل عاملة';
  }

  @override
  String get sizeGuideT => 'كم ساعة تحتاج؟';

  @override
  String get sizeGuideSub => 'دليل تقريبي للتنظيف المنتظم بعاملة واحدة';

  @override
  String get twoCleanersRec => 'ننصح بعاملتين';

  @override
  String get sizeGuideNote =>
      'يستغرق التنظيف العميق وتنظيف الانتقال عادةً ساعة إلى ساعتين إضافيتين.';

  @override
  String get full => 'ممتلئ';

  @override
  String legendPromo(Object pct) {
    return 'أيام فيها خصم $pct% على المواعيد الصباحية';
  }

  @override
  String get duration => 'المدة';

  @override
  String get notSure => 'غير متأكد؟';

  @override
  String minFor(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'الحد الأدنى لهذه الخدمة $n ساعة',
      few: 'الحد الأدنى لهذه الخدمة $n ساعات',
      two: 'الحد الأدنى لهذه الخدمة ساعتان',
      one: 'الحد الأدنى لهذه الخدمة ساعة واحدة',
      zero: 'الحد الأدنى لهذه الخدمة $n ساعات',
    );
    return '$_temp0';
  }

  @override
  String get cleaners => 'عدد العاملات';

  @override
  String billable(Object n) {
    return 'ساعات العمل المحتسبة: $n';
  }

  @override
  String recCleaners(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ننصح بـ$n عاملات',
      two: 'ننصح بعاملتين',
    );
    return '$_temp0';
  }

  @override
  String get startTime => 'وقت البدء';

  @override
  String get fridayNote =>
      'تبدأ المواعيد يوم الجمعة الساعة 1:00 م بعد صلاة الجمعة.';

  @override
  String get todMorning => 'صباحًا';

  @override
  String get todAfternoon => 'بعد الظهر';

  @override
  String get todEvening => 'مساءً';

  @override
  String lastStart(Object h, Object time) {
    return 'آخر موعد بدء لمدة $h: $time';
  }

  @override
  String noTimes(Object day) {
    return 'لا مواعيد متاحة · $day';
  }

  @override
  String get noTimesB =>
      'تقليل الساعات أو عدد العاملات قد يتيح مواعيد أكثر، أو جرّب يومًا آخر.';

  @override
  String endsAround(Object time) {
    return 'ينتهي نحو $time';
  }

  @override
  String get estTotal => 'الإجمالي التقديري';

  @override
  String estTotalDisc(Object pct) {
    return 'الإجمالي التقديري · خصم $pct%';
  }

  @override
  String get pickTime => 'اختر وقتًا';

  @override
  String get slotFull => 'هذا الموعد محجوز بالكامل';

  @override
  String get slotOwn => 'لديك حجز آخر في هذا الوقت';

  @override
  String get slotPast => 'الموعد قريب جدًا للحجز';

  @override
  String get visitDetails => 'تفاصيل الزيارة';

  @override
  String get accessPh => 'رمز البوابة، الاستقبال، أي مدخل…';

  @override
  String get parking => 'المواقف';

  @override
  String get specialPh => 'أي شيء يجب أن يعرفه الفريق';

  @override
  String get contactVisit => 'رقم التواصل لهذه الزيارة';

  @override
  String get contactVisitHint => 'سيتصل الفريق بهذا الرقم عند الحاجة.';

  @override
  String get review => 'المراجعة';

  @override
  String get area => 'المنطقة';

  @override
  String get areaSub => 'المناطق التي تخدمها كليني حاليًا';

  @override
  String get areaOther => 'منطقتي غير موجودة';

  @override
  String get chooseArea => 'اختر المنطقة';

  @override
  String get addressSaved => 'تم حفظ العنوان';

  @override
  String get addressRemoved => 'تم حذف العنوان';

  @override
  String get saveAs => 'احفظ باسم';

  @override
  String get labelPh => 'سمِّ هذا العنوان';

  @override
  String get propertyType => 'نوع العقار';

  @override
  String get notifyArea => 'سنبلغك عندما تصل كليني إلى منطقتك';

  @override
  String get notifyMe => 'أبلغني';

  @override
  String get plateBuilding => 'مبنى';

  @override
  String get plateStreet => 'شارع';

  @override
  String get plateZone => 'منطقة';

  @override
  String get plateHint => 'انسخ الأرقام من لوحة العنوان الزرقاء على مبناك.';

  @override
  String get zone => 'المنطقة';

  @override
  String get street => 'الشارع';

  @override
  String get building => 'المبنى';

  @override
  String get buildingName => 'اسم المبنى أو البرج';

  @override
  String get buildingNamePh => 'مثال: بورتو أرابيا، برج 12';

  @override
  String get unit => 'الوحدة / الشقة';

  @override
  String get floor => 'الطابق';

  @override
  String get removeAddress => 'حذف هذا العنوان';

  @override
  String get saveAddress => 'حفظ العنوان';

  @override
  String get editAddress => 'تعديل العنوان';

  @override
  String get newAddress => 'عنوان جديد';

  @override
  String get mapLabel => 'خريطة. اضغط لوضع دبوس.';

  @override
  String get mapTap => 'اختياري · اضغط لوضع دبوس';

  @override
  String get mapMovePin => 'اضغط مجددًا لنقل الدبوس';

  @override
  String get instructions => 'التعليمات';

  @override
  String get addSupplies => 'الفريق يحضر المستلزمات';

  @override
  String addSuppliesB(Object v) {
    return 'المنتجات والمعدات، +$v لكل ساعة عمل';
  }

  @override
  String get priceDetails => 'تفاصيل السعر';

  @override
  String kvSupplies(Object rate, Object n) {
    return 'المستلزمات · $rate × $n س';
  }

  @override
  String get kvSuppliesShort => 'المستلزمات والمعدات';

  @override
  String kvDiscountFirst(Object pct) {
    return 'الحجز الأول −$pct%';
  }

  @override
  String kvDiscountMorning(Object pct) {
    return 'عرض الصباح −$pct%';
  }

  @override
  String get kvTax => 'الضريبة';

  @override
  String get priceServerNote =>
      'تحسب كليني السعر وتتحقق منه مجددًا عند التأكيد.';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get payOnline => 'بطاقة إلكترونيًا';

  @override
  String get payOnlineB => 'بطاقة خصم أو ائتمان، بحماية شريك الدفع';

  @override
  String policyCleany(Object h) {
    return 'يمكن تغيير موعد حجوزات كليني حتى $h ساعة قبل البدء.';
  }

  @override
  String policyPartnerFree(Object company, Object when, Object pct) {
    return 'للإلغاء أرسل طلبًا إلى $company. إذا قُبل قبل $when فلا رسوم، وبعده $pct%.';
  }

  @override
  String policyPartnerLate(Object company, Object pct) {
    return 'يقترب موعد هذا الحجز: إذا قبلت $company طلب الإلغاء تُطبق رسوم بنسبة $pct%.';
  }

  @override
  String get confirmTerms =>
      'بالتأكيد فإنك توافق على شروط الخدمة وسياسة التعديل والإلغاء.';

  @override
  String get continuePay => 'المتابعة للدفع';

  @override
  String get confirmBooking => 'تأكيد الحجز';

  @override
  String get securePayment => 'دفع آمن';

  @override
  String get securePaymentSub => 'تذهب بيانات البطاقة مباشرة إلى مزود الدفع.';

  @override
  String get cardNumber => 'رقم البطاقة';

  @override
  String get expiry => 'تاريخ الانتهاء';

  @override
  String get nameOnCard => 'الاسم على البطاقة';

  @override
  String payAmount(Object v) {
    return 'ادفع $v';
  }

  @override
  String get demoCard => 'بطاقات تجريبية دون دفع حقيقي:';

  @override
  String get demoCardOk => 'بطاقة مقبولة';

  @override
  String get demoCardDecline => 'بطاقة مرفوضة';

  @override
  String get cardSafety => 'لا تحتفظ كليني برقم بطاقتك كاملًا.';

  @override
  String get payStepAuth => 'التحقق من البطاقة';

  @override
  String get payStepVerify => 'تؤكد كليني الدفع مع مزود الخدمة';

  @override
  String get payStepBook => 'إنشاء حجزك';

  @override
  String get payVerifyNote =>
      'لا يُنشأ الحجز إلا بعد أن يتحقق خادم كليني من الدفع.';

  @override
  String get slotGoneT => 'حُجز هذا الموعد للتو';

  @override
  String get slotGoneB =>
      'حجزه شخص آخر قبل لحظات. اختر موعدًا آخر، وبقية بياناتك محفوظة.';

  @override
  String get pickAnother => 'اختر موعدًا آخر';

  @override
  String get coErrSlotTaken => 'لم يعد هذا الموعد متاحًا. اختر موعدًا آخر.';

  @override
  String get coErrCardDeclined =>
      'رفض البنك هذه البطاقة. جرّب بطاقة أخرى أو اختر الدفع عند الاستلام.';

  @override
  String get coErrCardInvalid => 'تحقق من رقم البطاقة.';

  @override
  String get coErrPaymentRequired => 'تعذّر تأكيد الدفع، ولم يُخصم أي مبلغ.';

  @override
  String get coErrExpired => 'انتهت مهلة الدفع. يُرجى التأكيد مرة أخرى.';

  @override
  String get coErrOutsideArea => 'لا تخدم كليني هذا العنوان بعد.';

  @override
  String get coErrNoAddress => 'اختر عنوانًا لهذه الزيارة.';

  @override
  String get coErrBadDuration => 'اختر مدة تسمح بها هذه الخدمة.';

  @override
  String get coErrValidation => 'تحقق من رقم التواصل لهذه الزيارة.';

  @override
  String get bookingReceivedE => 'شكرًا لك';

  @override
  String get bookingReceivedT => 'تم استلام حجزك';

  @override
  String get bookingReceivedB =>
      'سنؤكد موعدك قريبًا، وستصلك التحديثات هنا وعبر الإشعارات.';

  @override
  String get ssReceived => 'تم استلام الطلب';

  @override
  String get ssConfirming => 'جارٍ تأكيد موعدك';

  @override
  String get ssConfirmed => 'تم تأكيد الموعد';

  @override
  String get ssAssigning => 'تعيين فريقك';

  @override
  String ssAssigned(Object names) {
    return 'الفريق: $names';
  }

  @override
  String paidWith(Object brand, Object last4) {
    return 'مدفوع ببطاقة $brand •••• $last4';
  }

  @override
  String get trackBooking => 'تتبّع الحجز';

  @override
  String get backHome => 'العودة إلى الرئيسية';

  @override
  String get rateClean => 'قيّم التنظيف';

  @override
  String get upcoming => 'القادمة';

  @override
  String get past => 'السابقة';

  @override
  String arrivedAt(Object time) {
    return 'الوصول $time';
  }

  @override
  String get getHelp => 'المساعدة';

  @override
  String durHM(int h, int m) {
    return '$h س $m د';
  }

  @override
  String durH(int h) {
    return '$h س';
  }

  @override
  String durM(int m) {
    return '$m د';
  }

  @override
  String progressOver(Object time, Object el, Object total) {
    return 'بدأ الساعة $time · مضى $el، أكثر من المدة المحجوزة $total';
  }

  @override
  String progressNote(Object time, Object el, Object total) {
    return 'بدأ الساعة $time · مضى $el من $total';
  }

  @override
  String teamRole(Object company) {
    return 'فريق $company';
  }

  @override
  String get withSupplies => 'الفريق يحضر المستلزمات';

  @override
  String checklistDone(Object n, Object total) {
    return 'أُنجز $n من $total';
  }

  @override
  String get checklistAllDone => 'أُنجزت جميع مهام القائمة.';

  @override
  String get paymentStatusSep => 'الدفع';

  @override
  String feeApplied(Object v) {
    return 'رسوم الإلغاء: $v';
  }

  @override
  String collectedBy(Object name, Object time) {
    return 'تم التحصيل بواسطة $name الساعة $time';
  }

  @override
  String get viewReceipt => 'عرض الإيصال';

  @override
  String get yourReview => 'تقييمك';

  @override
  String get reviewModeration => 'تتم مراجعة تقييمك قبل نشره.';

  @override
  String requestRef(Object ref) {
    return 'الطلب $ref';
  }

  @override
  String get reschedule => 'تغيير الموعد';

  @override
  String reschedLate(Object h) {
    return 'لا يمكن تغيير الموعد من التطبيق خلال $h ساعة من البدء.';
  }

  @override
  String get cleanyNoCancelNote =>
      'يمكن تغيير موعد حجوزات كليني، لكن لا يمكن إلغاؤها.';

  @override
  String servicesInVisit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n خدمات في زيارة واحدة',
      two: 'خدمتان في زيارة واحدة',
    );
    return '$_temp0';
  }

  @override
  String visitOf(Object h) {
    return 'زيارة واحدة مدتها $h';
  }

  @override
  String get requestCancel => 'طلب الإلغاء';

  @override
  String get crT => 'طلب إلغاء الحجز';

  @override
  String crWho(Object company) {
    return 'تراجع $company طلبك وتقبله أو ترفضه.';
  }

  @override
  String crFreeRefund(Object company, Object v) {
    return 'أُرسل قبل انتهاء وقت الإلغاء المجاني: إذا قبلت $company فلا رسوم، ويُعاد $v إلى بطاقتك.';
  }

  @override
  String crFree(Object company) {
    return 'أُرسل قبل انتهاء وقت الإلغاء المجاني: إذا قبلت $company فلا يوجد ما تدفعه.';
  }

  @override
  String crFeeRefund(Object company, Object pct, Object fee, Object v) {
    return 'انتهى وقت الإلغاء المجاني. إذا قبلت $company تُطبق رسوم بنسبة $pct% قيمتها $fee، ويُعاد $v إلى بطاقتك.';
  }

  @override
  String crFee(Object company, Object pct, Object fee) {
    return 'انتهى وقت الإلغاء المجاني. إذا قبلت $company تُطبق رسوم بنسبة $pct% قيمتها $fee تُدفع عبر التطبيق.';
  }

  @override
  String get cancelWhy => 'أخبرنا بالسبب';

  @override
  String get crNote => 'رسالة إلى الشركة';

  @override
  String get crNotePh => 'أي شيء يجب أن تعرفه الشركة';

  @override
  String get crSend => 'إرسال الطلب';

  @override
  String get keepBooking => 'الإبقاء على الحجز';

  @override
  String crSentToast(Object company) {
    return 'أُرسل الطلب إلى $company';
  }

  @override
  String get crSentBtn => 'تم إرسال الطلب';

  @override
  String get crPendingPill => 'طلب إلغاء';

  @override
  String get crPendingT => 'تم طلب الإلغاء';

  @override
  String crPendingB(Object company, Object time) {
    return 'أُرسل إلى $company الساعة $time، ويبقى حجزك كما هو حتى يصل الرد.';
  }

  @override
  String crFeeIf(Object fee) {
    return 'رسوم $fee عند القبول';
  }

  @override
  String get crNoFee => 'دون رسوم عند القبول';

  @override
  String get crDeclinedT => 'رُفض طلب الإلغاء';

  @override
  String crDeclinedB(Object company) {
    return 'رفضت $company طلبك، لذا يبقى حجزك قائمًا، ويمكنك تغيير موعده.';
  }

  @override
  String get crAcceptedT => 'قُبل طلب الإلغاء';

  @override
  String crAcceptedB(Object company, Object time) {
    return 'قبلت $company طلبك الساعة $time.';
  }

  @override
  String get errAlreadyRequested => 'أرسلت طلب إلغاء لهذا الحجز من قبل.';

  @override
  String get errCancelPending =>
      'لهذا الحجز طلب إلغاء بانتظار الرد، لذا لا يمكن تغيير الموعد الآن.';

  @override
  String get guestBookingsT => 'حجوزاتك تظهر هنا';

  @override
  String get guestBookingsB =>
      'سجّل الدخول أو أنشئ حسابًا للحجز ومتابعة كل زيارة والاطلاع على إيصالاتك.';

  @override
  String get signInOrCreate => 'سجّل الدخول أو أنشئ حسابًا';

  @override
  String get browseServices => 'تصفّح الخدمات';

  @override
  String get reschedToast => 'تم طلب الموعد الجديد';

  @override
  String get rescheduleT => 'تغيير الموعد';

  @override
  String reschedCurrent(Object when) {
    return 'الموعد الحالي: $when';
  }

  @override
  String get newDate => 'التاريخ الجديد';

  @override
  String get newTime => 'وقت البدء الجديد';

  @override
  String get reschedSamePrice => 'يبقى السعر كما هو.';

  @override
  String reschedCharge(Object v) {
    return 'يكلّف الموعد الجديد $v إضافية تُخصم من البطاقة نفسها.';
  }

  @override
  String reschedRefund(Object v) {
    return 'يقل سعر الموعد الجديد بمقدار $v، وسنعيد الفرق إلى بطاقتك.';
  }

  @override
  String reschedReconfirm(Object company) {
    return 'تعيد $company تأكيد الموعد الجديد وتعيين الفريق.';
  }

  @override
  String get confirmChange => 'تأكيد الموعد الجديد';

  @override
  String get receipt => 'الإيصال';

  @override
  String get bookingRef => 'الحجز';

  @override
  String get transaction => 'رقم العملية';

  @override
  String get collectedLabel => 'تم التحصيل بواسطة';

  @override
  String get refunded => 'المبلغ المسترد';

  @override
  String get amountAfterRefund => 'المبلغ بعد الاسترداد';

  @override
  String get amountPaid => 'المبلغ المدفوع';

  @override
  String get noUpcomingT => 'لا حجوزات قادمة';

  @override
  String get noUpcomingB => 'اختر خدمة وموعدًا، ويستغرق ذلك دقيقة تقريبًا.';

  @override
  String get noPastT => 'لا حجوزات سابقة';

  @override
  String get noPastB => 'تظهر هنا الحجوزات المكتملة والملغاة والمرفوضة.';

  @override
  String refundDoneLine(Object v, Object ref) {
    return 'اكتمل استرداد $v · $ref';
  }

  @override
  String refundPendingLine(Object v, Object ref) {
    return 'جارٍ استرداد $v · $ref';
  }

  @override
  String get rtlNote => 'العربية، بتنسيق من اليمين إلى اليسار';

  @override
  String get editProfile => 'تعديل الحساب';

  @override
  String deletionPending(Object date) {
    return 'تم طلب حذف الحساب، وسيكتمل بحلول $date.';
  }

  @override
  String get deletionCancelled => 'تم إلغاء طلب الحذف';

  @override
  String get cancelRequest => 'إلغاء الطلب';

  @override
  String get gAccount => 'الحساب';

  @override
  String get personalDetails => 'البيانات الشخصية';

  @override
  String get savedAddresses => 'العناوين المحفوظة';

  @override
  String get security => 'تغيير كلمة المرور';

  @override
  String get gActivity => 'النشاط';

  @override
  String get bookingHistory => 'سجل الحجوزات';

  @override
  String get paymentsReceipts => 'المدفوعات والإيصالات';

  @override
  String get gPrefs => 'التفضيلات';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get gHelp => 'المساعدة';

  @override
  String get myRequests => 'طلبات الدعم';

  @override
  String get contactCleany => 'تواصل مع كليني';

  @override
  String get gLegal => 'الشؤون القانونية';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String versionLine(Object v) {
    return 'تطبيق كليني · الإصدار $v';
  }

  @override
  String get groupLine => 'إحدى شركات مجموعة تم القابضة';

  @override
  String get madeBy => 'تصميم وتطوير';

  @override
  String get demoTools => 'أدوات العرض التجريبي';

  @override
  String get demoToolsB =>
      'يعمل هذا النموذج ببيانات تجريبية محفوظة في متصفحك، والشركات الشريكة تجريبية إلى أن تنضم الشركات الفعلية.';

  @override
  String get openCustomerApp => 'فتح تطبيق العملاء';

  @override
  String get openTeamApp => 'فتح تطبيق الفريق';

  @override
  String get phoneChangeHint => 'لتغيير رقمك تواصل مع الدعم.';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get defaultLabel => 'الافتراضي';

  @override
  String get noAddressesT => 'لا عناوين محفوظة';

  @override
  String get noAddressesB => 'أضف عنوانًا للحجز بشكل أسرع.';

  @override
  String get noPaymentsT => 'لا مدفوعات بعد';

  @override
  String get noPaymentsB => 'تظهر إيصالاتك هنا بعد كل حجز.';

  @override
  String get cardsNote => 'يحتفظ مزود الدفع ببيانات البطاقات، وليس كليني.';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get signedInDevices => 'الأجهزة المسجّل دخولها';

  @override
  String get thisDevice => 'هذا الجهاز';

  @override
  String get activeNow => 'نشط الآن';

  @override
  String get othersSignedOut => 'تم تسجيل الخروج من الأجهزة الأخرى';

  @override
  String get signOutOthers => 'تسجيل الخروج من الأجهزة الأخرى';

  @override
  String get securityNote =>
      'لا تشارك كلمة المرور أو رمز التحقق مع أحد، لا عبر الهاتف ولا الرسائل ولا البريد.';

  @override
  String get whatWeSend => 'ما نرسله';

  @override
  String get npBooking => 'تحديثات الحجز';

  @override
  String get npBookingB => 'التأكيد والفريق والبدء والإنجاز. مفعّلة دائمًا.';

  @override
  String get npReminders => 'التذكيرات';

  @override
  String get npRemindersB => 'قبل موعدك بيوم';

  @override
  String get npOffers => 'العروض والخصومات';

  @override
  String get npOffersB => 'خصومات من حين لآخر، لا تزيد عن مرة أسبوعيًا.';

  @override
  String get howWeSend => 'طريقة الإرسال';

  @override
  String get npPush => 'الإشعارات الفورية';

  @override
  String get npSms => 'الرسائل النصية';

  @override
  String get npEmail => 'البريد الإلكتروني';

  @override
  String get npAlwaysOn => 'مفعّل دائمًا';

  @override
  String get npNote => 'تحديثات الحجز ضرورية لتنفيذ موعدك، لذا تبقى مفعّلة.';

  @override
  String get deletionRequestedToast => 'تم طلب الحذف';

  @override
  String get deleteT => 'حذف حسابك';

  @override
  String get deleteB =>
      'سنحذف حسابك خلال 30 يومًا، ويمكنك حتى ذلك الحين إلغاء الطلب من صفحة حسابك.';

  @override
  String get del1 => 'ملفك الشخصي وعناوينك المحفوظة';

  @override
  String get del2 => 'الحجوزات القادمة، وتُغلق وفق السياسة المعتادة';

  @override
  String get del3 => 'تفضيلات الإشعارات والتسويق';

  @override
  String get delKeep =>
      'نحتفظ بالإيصالات وسجلات الدفع للمدة التي يشترطها القانون.';

  @override
  String get delConfirm => 'أدرك أنه لا يمكن التراجع عن ذلك بعد 30 يومًا.';

  @override
  String get requestDeletion => 'طلب الحذف';

  @override
  String get helpT => 'كيف نساعدك؟';

  @override
  String get searchHelp => 'ابحث في الأسئلة';

  @override
  String get noResultsT => 'لا نتائج';

  @override
  String get noResultsB => 'جرّب كلمات أخرى أو تواصل معنا.';

  @override
  String get stillNeedHelp => 'ما زلت بحاجة إلى مساعدة؟';

  @override
  String get stillNeedHelpB => 'تواصل معنا.';

  @override
  String get contact => 'تواصل';

  @override
  String get contactT => 'نحن هنا لمساعدتك';

  @override
  String get contactHours => 'يوميًا من 10:00 ص إلى 6:30 م';

  @override
  String get tapCopy => 'اضغط للنسخ';

  @override
  String get ourOffice => 'مكتبنا';

  @override
  String get sendRequest => 'إرسال طلب';

  @override
  String quoteFor(Object svc) {
    return 'عرض سعر: $svc';
  }

  @override
  String get supportRequest => 'طلب دعم';

  @override
  String get noRequestsT => 'لا طلبات';

  @override
  String get noRequestsB => 'تظهر هنا الطلبات والشكاوى التي ترسلها مع حالتها.';

  @override
  String openedOn(Object date) {
    return 'فُتح في $date';
  }

  @override
  String get tkOpen => 'مستلم';

  @override
  String get tkInReview => 'قيد المراجعة';

  @override
  String get tkResolved => 'تم الحل';

  @override
  String get tkDescOpen => 'استلمنا طلبك';

  @override
  String get tkDescInReview => 'يتابع فريق خدمة العملاء طلبك';

  @override
  String get tkDescResolved => 'نبلغك بالنتيجة';

  @override
  String get resResolvedReclean =>
      'أرسلنا الفريق في صباح اليوم التالي لإكمال زجاج الشرفة دون أي رسوم.';

  @override
  String get yourMessage => 'رسالتك';

  @override
  String get requestSent => 'تم إرسال الطلب';

  @override
  String get newRequest => 'طلب جديد';

  @override
  String get aboutBooking => 'ما الحجز المعني؟';

  @override
  String get notBooking => 'لا يتعلق بحجز';

  @override
  String get whatHappened => 'ماذا حدث؟';

  @override
  String get tellUsMore => 'أخبرنا بالتفاصيل';

  @override
  String get tellUsMorePh => 'ماذا حدث، وما الذي يحل المشكلة برأيك؟';

  @override
  String get addPhoto => 'صورة';

  @override
  String get addPhotoB => 'أضف صورة';

  @override
  String get requestNote =>
      'ستحصل على رقم مرجعي ويمكنك متابعة الحالة من طلبات الدعم.';

  @override
  String get reviewThanks => 'شكرًا لتقييمك';

  @override
  String get rvErrAlreadyReviewed => 'سبق أن قيّمت هذا الحجز.';

  @override
  String get rvErrNotCompleted => 'يمكنك التقييم بعد اكتمال الحجز.';

  @override
  String howDid(Object names) {
    return 'كيف كان أداء $names؟';
  }

  @override
  String get rateWord1 => 'سيئ';

  @override
  String get rateWord2 => 'دون المتوقع';

  @override
  String get rateWord3 => 'مقبول';

  @override
  String get rateWord4 => 'جيد';

  @override
  String get rateWord5 => 'ممتاز';

  @override
  String get whatWentWell => 'ما الذي أعجبك؟';

  @override
  String get whatToImprove => 'ما الذي يمكن تحسينه؟';

  @override
  String get writeReview => 'اكتب تقييمًا';

  @override
  String get writeReviewPh => 'شارك تفاصيل تفيد العملاء الآخرين وفريقنا';

  @override
  String get lowRatingNote => 'نأسف لذلك. إن حدث خطأ ما فأخبرنا وسنعالجه.';

  @override
  String get submitReview => 'إرسال التقييم';

  @override
  String get nfAll => 'الكل';

  @override
  String get nfBookings => 'الحجوزات';

  @override
  String get nfSupport => 'الدعم';

  @override
  String get nfOffers => 'العروض';

  @override
  String get noUpdatesT => 'لا جديد';

  @override
  String get noUpdatesB => 'تظهر هنا تحديثات الحجوزات والتذكيرات.';

  @override
  String get manageNotifications => 'إدارة الإشعارات';

  @override
  String get nWelcomeT => 'أهلًا بك في كليني';

  @override
  String get nWelcomeB => 'حجزك الأول بخصم 15%. احجز خلال دقيقة تقريبًا.';

  @override
  String get nBookingReceivedT => 'تم استلام الحجز';

  @override
  String nBookingReceivedB(Object svc, Object when) {
    return '$svc · $when. سنؤكده قريبًا.';
  }

  @override
  String get nBookingConfirmedT => 'تم تأكيد الحجز';

  @override
  String nBookingConfirmedB(Object company, Object svc, Object when) {
    return 'أكدت $company حجز $svc في $when.';
  }

  @override
  String get nBookingAssignedT => 'فريقك جاهز';

  @override
  String nBookingAssignedB(Object names, Object when) {
    return 'الفريق: $names · $when.';
  }

  @override
  String nBookingAssignedBTech(Object names, Object when) {
    return 'يصل $names في $when.';
  }

  @override
  String nReminderT(Object svc) {
    return 'موعد قريب: $svc';
  }

  @override
  String nReminderB(Object when, Object names) {
    return '$when مع $names. تأكد من إمكانية دخول الفريق.';
  }

  @override
  String get nJobStartedT => 'بدأ التنظيف';

  @override
  String nJobStartedB(Object name, Object svc) {
    return 'بدأ العمل على $svc مع $name.';
  }

  @override
  String get nJobCompletedT => 'اكتمل التنظيف';

  @override
  String nJobCompletedB(Object name, Object svc) {
    return 'كيف كان أداء $name؟ قيّم الخدمة واطّلع على الإيصال.';
  }

  @override
  String get nTeamOnWayT => 'فريقك في الطريق';

  @override
  String nTeamOnWayB(Object name, Object svc) {
    return '$name في الطريق إليك من أجل $svc.';
  }

  @override
  String get nBookingCancelledT => 'تم إلغاء الحجز';

  @override
  String nBookingCancelledB(Object svc, Object when) {
    return 'تم إلغاء $svc في $when.';
  }

  @override
  String nFeeNote(Object fee) {
    return 'رسوم الإلغاء: $fee.';
  }

  @override
  String get nCancelRequestedT => 'أُرسل طلب الإلغاء';

  @override
  String nCancelRequestedB(Object company, Object svc, Object when) {
    return 'سترد $company على طلبك لإلغاء $svc في $when.';
  }

  @override
  String nFeeIfAccepted(Object fee) {
    return 'عند القبول تُطبق رسوم قدرها $fee.';
  }

  @override
  String get nCancelAcceptedT => 'قُبل طلب الإلغاء';

  @override
  String nCancelAcceptedB(Object company, Object svc, Object when) {
    return 'ألغت $company حجز $svc في $when.';
  }

  @override
  String nRefundNote(Object amount) {
    return 'جارٍ إعادة $amount إلى بطاقتك.';
  }

  @override
  String get nCancelDeclinedT => 'رُفض طلب الإلغاء';

  @override
  String nCancelDeclinedB(Object company, Object svc, Object when) {
    return 'رفضت $company طلبك، لذا يبقى حجز $svc في $when قائمًا، ويمكنك تغيير موعده.';
  }

  @override
  String get nBookingRescheduledT => 'تم طلب موعد جديد';

  @override
  String nBookingRescheduledB(Object when) {
    return 'نعمل على تأكيد موعد $when.';
  }

  @override
  String nDiffMore(Object amount) {
    return 'خُصم $amount إضافية من بطاقتك.';
  }

  @override
  String nDiffLess(Object amount) {
    return 'أُعيد $amount إلى بطاقتك.';
  }

  @override
  String get nBookingUnableT => 'تعذّر تنفيذ هذا الموعد';

  @override
  String nBookingUnableB(Object company, Object when) {
    return 'لا يتوفر فريق لدى $company في $when، ولا يوجد ما تدفعه.';
  }

  @override
  String get nRefundStartedT => 'بدأ الاسترداد';

  @override
  String nRefundStartedB(Object amount) {
    return 'جارٍ إعادة $amount إلى بطاقتك.';
  }

  @override
  String get nRefundDoneT => 'اكتمل الاسترداد';

  @override
  String nRefundDoneB(Object amount) {
    return 'أُعيد $amount إلى بطاقتك.';
  }

  @override
  String nTicketCreatedT(Object ref) {
    return 'استلمنا الطلب $ref';
  }

  @override
  String get nTicketCreatedB => 'سيراجعه فريق خدمة العملاء قريبًا.';

  @override
  String nTicketUpdateT(Object ref) {
    return 'الطلب $ref قيد المراجعة';
  }

  @override
  String get nTicketUpdateB => 'يعمل أحد أعضاء فريقنا على متابعته.';

  @override
  String nTicketResolvedT(Object ref) {
    return 'تم حل الطلب $ref';
  }

  @override
  String get nTicketResolvedB => 'اضغط لمعرفة ما قمنا به.';

  @override
  String nQuoteReceivedT(Object ref) {
    return 'طلب المعاينة $ref';
  }

  @override
  String nQuoteReceivedB(Object company, Object quotes) {
    return 'ستتصل بك $company لترتيب زيارة معاينة: $quotes.';
  }

  @override
  String get nQuoteUpdateT => 'نعمل على طلبك';

  @override
  String nQuoteUpdateB(Object company, Object ref) {
    return 'ستتصل بك $company قريبًا بخصوص $ref.';
  }

  @override
  String get nPromoMorningT => 'عرض الصباح: خصم 10%';

  @override
  String get nPromoMorningB =>
      'اختر فترة الصباح من الأحد إلى الأربعاء ووفّر تلقائيًا.';

  @override
  String get nDeletionRequestedT => 'تم طلب حذف الحساب';

  @override
  String get nDeletionRequestedB =>
      'سنكمله خلال 30 يومًا، ويمكنك الإلغاء من صفحة حسابك.';

  @override
  String get nJobAssignedT => 'مهمة جديدة';

  @override
  String nJobAssignedB(Object svc, Object when, Object area) {
    return '$svc · $when · $area';
  }

  @override
  String get nJobChangedT => 'تغيّر موعد مهمة';

  @override
  String nJobChangedB(Object ref) {
    return 'للمهمة $ref موعد جديد. راجع جدولك.';
  }

  @override
  String get nJobCancelledT => 'أُلغيت مهمة';

  @override
  String nJobCancelledB(Object ref, Object when) {
    return 'أُلغيت المهمة $ref في $when.';
  }

  @override
  String get nJobReminderT => 'مهمتك التالية خلال ساعة';

  @override
  String nJobReminderB(Object svc, Object time, Object area) {
    return '$svc الساعة $time · $area';
  }

  @override
  String get nIssueAckT => 'تم إبلاغ المشرف';

  @override
  String nIssueAckB(Object ref, Object type) {
    return 'استلمنا بلاغك للمهمة $ref: $type.';
  }

  @override
  String get tabTop10 => 'أفضل 10';

  @override
  String get notificationsT => 'الإشعارات';

  @override
  String notificationsUnread(Object n) {
    return 'الإشعارات، $n غير مقروءة';
  }

  @override
  String get hotline => 'الخط الساخن والمساعدة';

  @override
  String get categoriesE => 'التصنيفات';

  @override
  String get categoriesT => 'تنظيف أم صيانة؟';

  @override
  String get featuredE => 'شركات مميزة';

  @override
  String get featuredT => 'شركاء كليني';

  @override
  String fromRate(Object v) {
    return 'من $v/ساعة';
  }

  @override
  String rateShort(Object v) {
    return '$v/ساعة';
  }

  @override
  String get hourWord => 'ساعة';

  @override
  String get currencyShort => 'ر.ق';

  @override
  String get freeInspection => 'معاينة أولًا';

  @override
  String get inspectionFree => 'معاينة مجانية';

  @override
  String inspectionFee(String v) {
    return 'معاينة $v';
  }

  @override
  String get quoteAfterFreeInspection => 'معاينة مجانية ثم عرض سعر';

  @override
  String get companiesT => 'الشركات الشريكة';

  @override
  String get companiesSub => 'احجز من الشركة الشريكة عبر صفحتها.';

  @override
  String get searchCompanies => 'الشركات';

  @override
  String get fCleaning => 'التنظيف';

  @override
  String get noCompaniesT => 'لا توجد شركات مطابقة';

  @override
  String get noCompaniesB => 'جرّب بحثًا أو تصنيفًا آخر.';

  @override
  String get coServices => 'الخدمات';

  @override
  String get coReviews => 'التقييمات';

  @override
  String get coAbout => 'نبذة';

  @override
  String get coJobs => 'مهام منجزة';

  @override
  String get coRating => 'التقييم';

  @override
  String get coConfirms => 'يؤكد خلال';

  @override
  String coConfirmsV(Object n) {
    return '~$n د';
  }

  @override
  String get coSince => 'في قطر منذ';

  @override
  String get coLanguages => 'اللغات';

  @override
  String get coHours => 'ساعات العمل';

  @override
  String get coHoursV => 'يوميًا 8:00 ص – 8:00 م · الجمعة من 1:00 م';

  @override
  String get coAreas => 'المناطق';

  @override
  String get coAreasV => 'جميع مناطق خدمة كليني';

  @override
  String get coCheckedT => 'موثّقة من كليني';

  @override
  String get coCheckedB =>
      'تم التحقق من الرخصة التجارية وسجلات الفريق قبل الانضمام، ولا تأتي التقييمات إلا من عملاء حجزوا فعلًا.';

  @override
  String get coInhouseB => 'موظفون لدى كليني ومدرّبون تحت إشرافها.';

  @override
  String get coGroup => 'إحدى شركات مجموعة تم القابضة';

  @override
  String coOffer(Object pct, Object svc) {
    return 'خصم $pct% على $svc';
  }

  @override
  String coRatingBased(Object n) {
    return 'بناءً على $n تقييمًا';
  }

  @override
  String get coYourReview => 'تقييمك';

  @override
  String get coQuoteOnly => 'عروض أسعار بعد المعاينة';

  @override
  String get pickCoService => 'أي خدمة؟';

  @override
  String byCompany(Object name) {
    return 'من $name';
  }

  @override
  String get company => 'الشركة';

  @override
  String get top10E => 'أفضل 10';

  @override
  String get top10T => 'أفضل 10 شركات';

  @override
  String get top10Sub => 'أفضل عشر شركات شريكة على كليني حاليًا.';

  @override
  String get top10HomeT => 'الشركات الشريكة الأعلى تقييمًا';

  @override
  String get top10HowT => 'كيف يُحتسب الترتيب:';

  @override
  String get top10HowB =>
      'تُرتَّب الشركات حسب تقييم العملاء وعدد التقييمات والمهام المنجزة، ويُحتسب التقييم المبني على مراجعات قليلة بوزن أقل. ولا يمكن لأي شركة أن تدفع مقابل مكانها.';

  @override
  String get top10First => 'الأعلى تقييمًا';

  @override
  String get top10Foot =>
      'يتحدث الترتيب مع تقييمات العملاء لزياراتهم. هذه شركات تجريبية إلى أن تنضم الشركات الفعلية عبر طلب الشراكة.';

  @override
  String top10Rank(Object n) {
    return 'المرتبة $n في أفضل 10';
  }

  @override
  String rankLabel(Object n) {
    return 'المرتبة $n';
  }

  @override
  String get seeTop10 => 'عرض قائمة أفضل 10 كاملة';

  @override
  String nReviewsShort(Object n) {
    return '$n تقييم';
  }

  @override
  String nJobsShort(Object n) {
    return '$n مهمة';
  }

  @override
  String get allCompanies => 'كل الشركات الشريكة';

  @override
  String get ctaTop10 => 'عرض أفضل 10';

  @override
  String get cleanyServices => 'خدمات كليني';

  @override
  String get cleanyServicesSub => 'خدمات التنظيف والصيانة من كليني.';

  @override
  String get cleanyServicesStrip => 'التنظيف والصيانة من كليني';

  @override
  String get cleanyCleaningE => 'تنظيف كليني';

  @override
  String get cleanyMaintE => 'صيانة كليني';

  @override
  String get cleaningServices => 'خدمات التنظيف';

  @override
  String get maintenanceServices => 'خدمات الصيانة';

  @override
  String nServicesBook(Object n) {
    return '$n خدمات · احجز بالساعة';
  }

  @override
  String nServicesInspect(Object n) {
    return '$n خدمات · معاينة أولًا';
  }

  @override
  String get byCleany => 'من كليني';

  @override
  String get requestQuoteLong => 'اطلب معاينة';

  @override
  String get maintTickNote =>
      'اختر خدمة أو أكثر، فمعاينة واحدة تشملها كلها، ثم يصلك عرض سعر واضح.';

  @override
  String get maintPickShort => 'اختر الخدمات';

  @override
  String get requestInspectionShort => 'اطلب معاينة';

  @override
  String nServicesTicked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n خدمات',
      two: 'خدمتان',
      one: 'خدمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get multiCtaT => 'عدة خدمات في زيارة واحدة';

  @override
  String multiCtaB(Object n) {
    return 'فريق واحد وموعد واحد وإجمالي واحد، حتى $n ساعات.';
  }

  @override
  String get sampleCompaniesNote =>
      'الشركات الشريكة المعروضة هنا بيانات تجريبية إلى أن تنضم الشركات الفعلية عبر طلب الشراكة.';

  @override
  String get fQuotes => 'معاينة أولًا';

  @override
  String get coTickHint =>
      'اختر خدمة أو أكثر، فتُنفَّذ الخدمات المتعددة في زيارة واحدة بإجمالي واحد.';

  @override
  String get coTickFirst => 'اختر الخدمات التي تريدها أولًا.';

  @override
  String get coTickQuoteFirst => 'اختر الخدمات التي تحتاج معاينتها.';

  @override
  String get chooseServices => 'اختر الخدمات';

  @override
  String bookNServices(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'احجز $n خدمات',
      two: 'احجز الخدمتين',
    );
    return '$_temp0';
  }

  @override
  String get coChangesT => 'التعديل والإلغاء';

  @override
  String coChangesCleany(Object h) {
    return 'غيّر الموعد حتى $h ساعة قبل البدء.';
  }

  @override
  String coChangesPartner(Object r, Object h, Object pct) {
    return 'غيّر الموعد حتى $r ساعة قبل البدء. وللإلغاء أرسل طلبًا، وإذا قبلته الشركة خلال $h ساعة من البدء تُطبق رسوم بنسبة $pct%.';
  }

  @override
  String get providedBy => 'مقدّمة من';

  @override
  String get bookedVia => 'محجوزة عبر كليني';

  @override
  String kvDiscountProvider(Object pct) {
    return 'عرض الشركة −$pct%';
  }

  @override
  String teamCompany(Object company) {
    return 'فريق $company';
  }

  @override
  String get updatesSub => 'عروض وأخبار ونصائح من كليني والشركات';

  @override
  String get fkAll => 'الكل';

  @override
  String get fkOffer => 'العروض';

  @override
  String get fkNews => 'الأخبار';

  @override
  String get fkTip => 'نصائح';

  @override
  String get kOffer => 'عرض';

  @override
  String get kNews => 'جديد';

  @override
  String get kTip => 'نصيحة';

  @override
  String get newBadge => 'جديد';

  @override
  String get ctaCompany => 'عرض الشركة';

  @override
  String get ctaBook => 'احجز الآن';

  @override
  String get ctaCategory => 'عرض الخدمات';

  @override
  String get manageOffers => 'إشعارات العروض';

  @override
  String get takePhoto => 'التقط صورة';

  @override
  String get choosePhotos => 'اختر صورًا';

  @override
  String photosHint(Object max) {
    return 'حتى $max صور، فهي تساعدنا على فهم المشكلة.';
  }

  @override
  String photosCount(Object n, Object max) {
    return '$n من $max صور';
  }

  @override
  String photoN(Object n) {
    return 'الصورة $n';
  }

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get issuePhotos => 'صور المشكلة';

  @override
  String get yourPhotos => 'صورك';

  @override
  String get contactNumber => 'رقم التواصل';

  @override
  String contactNumberQuoteCo(Object company) {
    return 'ستتصل بك $company على هذا الرقم لترتيب المعاينة.';
  }

  @override
  String get contactNumberSupport =>
      'سيتصل بك فريق خدمة العملاء على هذا الرقم إذا احتاج إلى تفاصيل.';

  @override
  String companyCallsOn(Object company, Object phone) {
    return 'ستتصل بك $company على الرقم $phone.';
  }

  @override
  String careCallsOn(Object phone) {
    return 'سيتصل بك فريق خدمة العملاء على الرقم $phone عند الحاجة.';
  }

  @override
  String get contactSub => 'يوميًا من 10:00 ص إلى 6:30 م';

  @override
  String get callUs => 'اتصل بنا';

  @override
  String get emailUs => 'راسلنا بالبريد';

  @override
  String get copyNumber => 'نسخ الرقم';

  @override
  String get copyEmail => 'نسخ البريد';

  @override
  String get sendRequestB => 'أبلغ عن مشكلة أو اطلب خدمة، مع الصور';

  @override
  String get myRequestsB => 'تابع طلباتك المرسلة';

  @override
  String get payLater => 'ادفع لاحقًا';

  @override
  String get pmNow => 'ادفع الآن';

  @override
  String get pmNowB => 'بالبطاقة إلكترونيًا قبل الموعد';

  @override
  String get pmLater => 'ادفع لاحقًا';

  @override
  String get pmLaterB => 'بالبطاقة للفريق أو برابط بعد الخدمة';

  @override
  String get pmCod => 'نقدًا بعد الزيارة';

  @override
  String get pmCodB => 'نقدًا للفريق عند الانتهاء';

  @override
  String get payCod => 'نقدًا بعد الزيارة';

  @override
  String get payNothing => 'لا يوجد ما تدفعه';

  @override
  String payCodV(Object v) {
    return 'ادفع $v نقدًا للفريق عند انتهاء العمل';
  }

  @override
  String get payCodHow => 'نقدًا بعد الزيارة · ادفع للفريق عند انتهاء العمل';

  @override
  String get payLaterT => 'ادفع بعد الخدمة';

  @override
  String get payLaterSub =>
      'لن يُخصم أي مبلغ الآن. اختر كيف ستدفع بعد أن ينتهي الفريق.';

  @override
  String get plDueLabel => 'يُستحق بعد الخدمة';

  @override
  String get plNothingNow => 'لا خصم اليوم';

  @override
  String get plChooseT => 'كيف ستدفع؟';

  @override
  String get plCard => 'بالبطاقة للفريق';

  @override
  String get plCardB =>
      'يحضر الفريق جهاز دفع، فتمرّر بطاقتك أو تدخلها عند الانتهاء.';

  @override
  String get plLink => 'رابط دفع';

  @override
  String get plLinkB =>
      'عند انتهاء الخدمة نرسل رابط دفع آمنًا إلى هاتفك والتطبيق، وتدفع بالبطاقة خلال 24 ساعة.';

  @override
  String get plCodHint =>
      'تدفع نقدًا؟ اختر «نقدًا بعد الزيارة» في صفحة المراجعة.';

  @override
  String get plHow => 'كيف يعمل';

  @override
  String get plHow1 => 'احجز الآن، ويُؤكَّد حجزك بالطريقة نفسها كالدفع الآن.';

  @override
  String get plHow2 => 'ينجز الفريق العمل، ولا تدفع إلا بعد انتهائه.';

  @override
  String plHow3(Object h) {
    return 'تغيّرت خططك؟ غيّر الموعد من الحجوزات حتى $h ساعة قبل البدء.';
  }

  @override
  String get plHow3Any => 'تغيّرت خططك؟ غيّر الموعد من الحجوزات.';

  @override
  String get plContinue => 'استخدم هذا';

  @override
  String payLaterHow(Object how) {
    return 'الدفع لاحقًا · $how';
  }

  @override
  String payAfterV(Object v) {
    return 'تدفع $v بعد الخدمة';
  }

  @override
  String get plChange => 'تغيير';

  @override
  String get plPaidCashTeam => 'دُفع نقدًا للفريق';

  @override
  String get plPaidCardTeam => 'دُفع بالبطاقة للفريق';

  @override
  String get payDueT => 'دفعة مستحقة';

  @override
  String payDueB(Object v) {
    return 'ادفع $v لهذا الحجز بالبطاقة.';
  }

  @override
  String payDueBtn(Object v) {
    return 'ادفع $v الآن';
  }

  @override
  String get payDueDone => 'تم استلام الدفعة، شكرًا لك!';

  @override
  String get payStepRecord => 'تسجيل الدفعة';

  @override
  String get payErrNothingDue => 'لا يوجد مبلغ مستحق لهذا الحجز.';

  @override
  String get linkAfterJob => 'رابط الدفع بعد انتهاء العمل';

  @override
  String reschedNewTotalLater(Object v) {
    return 'الإجمالي الجديد: $v، يُدفع بعد الخدمة.';
  }

  @override
  String nDiffMoreLater(Object amount) {
    return 'يزيد الإجمالي الجديد بمقدار $amount، ويُدفع بعد الخدمة.';
  }

  @override
  String nDiffLessLater(Object amount) {
    return 'يقل الإجمالي الجديد بمقدار $amount، ويُدفع بعد الخدمة.';
  }

  @override
  String get nPayLinkT => 'رابط الدفع جاهز';

  @override
  String nPayLinkB(Object amount, Object svc) {
    return 'ادفع $amount مقابل $svc. اضغط للدفع بأمان بالبطاقة.';
  }

  @override
  String get cardToCollect => 'استلام الدفع بالبطاقة بعد المهمة';

  @override
  String get cardCollected => 'تم الدفع بالبطاقة';

  @override
  String get cardCollectedBtn => 'تم الدفع بالبطاقة';

  @override
  String get takeCardT => 'استلام الدفع بالبطاقة';

  @override
  String takeCardB(Object v, Object name) {
    return 'استخدم جهاز الدفع لاستلام $v من $name.';
  }

  @override
  String get linkNothing =>
      'يدفع العميل عبر رابط بعد انتهاء المهمة، لا يوجد تحصيل.';

  @override
  String tagCollectCard(Object v) {
    return 'بطاقة $v';
  }

  @override
  String get tagPayLink => 'الدفع برابط';

  @override
  String get toCollect => 'للتحصيل';

  @override
  String get jiService => 'الخدمة';

  @override
  String get jiServices => 'الخدمات · زيارة واحدة';

  @override
  String jiServicesInVisit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n خدمات في هذه الزيارة',
      two: 'خدمتان في هذه الزيارة',
    );
    return '$_temp0';
  }

  @override
  String get jiOneChecklist => 'قائمة مهام واحدة تشمل كل خدمات هذه الزيارة.';

  @override
  String get jiLength => 'المدة';

  @override
  String get jiCustomer => 'العميل';

  @override
  String get jiWhere => 'الموقع';

  @override
  String get jiTeam => 'الفريق';

  @override
  String get jiPayment => 'الدفع';

  @override
  String get jiHasNotes => 'ملاحظات العميل';

  @override
  String get jiYou => 'أنت';

  @override
  String get bfTitle => 'احجز خدمة';

  @override
  String bfTitleCo(Object company) {
    return 'احجز مع $company';
  }

  @override
  String bfStep(Object n) {
    return 'الخطوة $n من 6';
  }

  @override
  String get bfSend => 'تأكيد طلب الحجز';

  @override
  String get bfSendPay => 'المتابعة إلى الدفع';

  @override
  String get bfPrice => 'السعر';

  @override
  String get bfQuote => 'عرض سعر';

  @override
  String get bfQuoteFree => 'يزورك فني أولًا ثم يصلك عرض سعر';

  @override
  String get bfAcctNote => 'من بيانات حسابك، والتعديلات هنا تخص هذا الحجز فقط.';

  @override
  String get bfPickCat => 'ما الذي تحتاجه؟';

  @override
  String get bfGrpCleaning => 'التنظيف';

  @override
  String get bfGrpMaint => 'الصيانة والإصلاحات';

  @override
  String get bfGrpMore => 'المرافق والخدمات المساندة';

  @override
  String get bfTypesMulti =>
      'اختر نوعًا أو أكثر، وينفذها فريق واحد في زيارة واحدة.';

  @override
  String get bfTypesMultiQ => 'اختر نوعًا أو أكثر: طلب واحد وعرض سعر واحد.';

  @override
  String bfTypesMax(Object n) {
    return 'حتى $n في طلب واحد';
  }

  @override
  String bfRate(Object v) {
    return '$v لكل ساعة عمل';
  }

  @override
  String bfRateFrom(Object v) {
    return 'ابتداءً من $v لكل ساعة عمل';
  }

  @override
  String get bfByQuote => 'بعرض سعر';

  @override
  String get bfCatChange => 'تغيير';

  @override
  String bfOnlyPartner(Object company) {
    return 'هذه خدمات $company';
  }

  @override
  String get bfPropertyT => 'المكان';

  @override
  String get bfLocationT => 'العنوان';

  @override
  String get addAddressBtn => 'إضافة عنوان';

  @override
  String get bfAddrNeeded => 'أضف عنوانك للمتابعة.';

  @override
  String get bfAddrIncomplete =>
      'تنقص هذا العنوان بعض التفاصيل. غيّره أو عدّله في عناوينك.';

  @override
  String get addrChange => 'تغيير';

  @override
  String get bfAreaPick => 'اختر المنطقة';

  @override
  String get bfAreaSub => 'المناطق التي تخدمها كليني';

  @override
  String get bfLocFail =>
      'موقعك غير متاح هنا، الصق رابطًا من خرائط Google بدلًا من ذلك.';

  @override
  String get bfLocOk => 'تمت إضافة موقعك';

  @override
  String get bfLocFinding => 'جارٍ تحديد موقعك…';

  @override
  String get bfAccessChips => 'تعليمات شائعة';

  @override
  String get bfWhenT => 'التاريخ والفترة';

  @override
  String get bfOpen => 'متاح';

  @override
  String get bfNoTeamShort => 'لا فريق';

  @override
  String get bfNoTeamDays => 'لا يوجد فريق متاح لهذه الخدمات في هذه الأيام.';

  @override
  String get bfNoTeamOthers => 'قد تتوفر مواعيد لدى شركة أخرى.';

  @override
  String get bfOtherCompanies => 'شركات أخرى';

  @override
  String get bfDiscardT => 'تجاهل إجاباتك؟';

  @override
  String get bfDiscardB => 'ستغادر نموذج الحجز ولن نحتفظ بما أدخلته.';

  @override
  String get bfDiscard => 'تجاهل';

  @override
  String get bfKeepEditing => 'متابعة التعديل';

  @override
  String get bfQuoteAcceptT => 'هل تقبل عرض السعر هذا؟';

  @override
  String bfQuoteAcceptB(Object amount) {
    return '$amount، تُدفع نقدًا للفريق بعد الزيارة.';
  }

  @override
  String bfConfirmNoteCo(Object company) {
    return 'تؤكد $company موعد الوصول بالضبط ضمن الفترة التي اخترتها.';
  }

  @override
  String get roleLead => 'قائد فريق';

  @override
  String get roleCleaner => 'عامل نظافة';

  @override
  String get roleTech => 'فني';

  @override
  String get bfFull => 'مكتمل';

  @override
  String get bfClosed => 'مغلق';

  @override
  String get bfSoon => 'قريب جدًا';

  @override
  String bfEarliest(Object when) {
    return 'أقرب موعد: $when';
  }

  @override
  String bfEarliestNone(Object n) {
    return 'لا يتوفر فريق خلال الأيام الـ$n القادمة، فاختر تاريخًا بدلًا من ذلك.';
  }

  @override
  String bfTooLong(String company) {
    return 'المدة أطول من زيارة واحدة مع $company. اختر خدمات أقل أو شركة أخرى.';
  }

  @override
  String get bfAltAdd => 'أضف تاريخًا بديلًا';

  @override
  String get bfAltRemove => 'إزالة التاريخ البديل';

  @override
  String get bfAltNone => 'لا يوجد';

  @override
  String bfMorningOffer(Object pct, Object days) {
    return '−$pct% صباح $days';
  }

  @override
  String get bfHoursEach => 'ساعات كل خدمة';

  @override
  String get bfHoursReset => 'استخدم التقدير';

  @override
  String get bfHEstimated => 'تقديري';

  @override
  String get bfHYours => 'من اختيارك';

  @override
  String bfWorkersRec(Object n) {
    return 'تقترح كليني $n';
  }

  @override
  String get bfAttachVideo => 'أضف فيديو';

  @override
  String bfAttachCount(Object n, Object max) {
    return '$n من $max صور';
  }

  @override
  String bfAttachHint(Object max) {
    return 'حتى $max صور.';
  }

  @override
  String bfVideoBig(Object mb) {
    return 'حجم الفيديو أكثر من $mb ميغابايت، جرّب مقطعًا أقصر.';
  }

  @override
  String bfVideoLabel(Object size) {
    return 'فيديو · $size';
  }

  @override
  String get bfEdit => 'تعديل';

  @override
  String get bfQuoteReasonType =>
      'تُسعَّر هذه الخدمة بعد معاينة أو مراجعة التفاصيل.';

  @override
  String get bfQuoteReasonChosen =>
      'طلبت عرض سعر، فنراجع التفاصيل ثم نرسله إليك للموافقة عليه.';

  @override
  String get bfPayCardHow => 'طريقة الدفع بالبطاقة';

  @override
  String get bfPayOnlineNow =>
      'يُدفع الآن بالبطاقة، ويُعاد كاملًا إذا تعذّر حضور كليني.';

  @override
  String get bfPayOnlineQuote => 'يُدفع بالبطاقة عند الموافقة على عرض السعر.';

  @override
  String bfPayCashB(Object v) {
    return '$v نقدًا للفريق عند إنجاز العمل.';
  }

  @override
  String get bfPayCashQuote =>
      'المبلغ الوارد في عرض السعر نقدًا للفريق عند إنجاز العمل.';

  @override
  String get bfTermsRead => 'شروط الخدمة';

  @override
  String get bfPrivacyRead => 'سياسة الخصوصية';

  @override
  String get bfErrFix => 'يرجى مراجعة الإجابات المحددة.';

  @override
  String get bfERequired => 'هذا الحقل مطلوب';

  @override
  String get bfEPhone => 'أدخل رقم جوال قطري من 8 أرقام';

  @override
  String get bfEEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String bfEShort(Object n) {
    return 'أخبرنا بالمزيد قليلًا (على الأقل $n أحرف)';
  }

  @override
  String bfETooBig(Object n) {
    return 'حتى $n';
  }

  @override
  String bfETooLong(Object n) {
    return 'حتى $n حرفًا';
  }

  @override
  String get bfENumber => 'أدخل رقمًا';

  @override
  String get bfEPast => 'اختر اليوم أو تاريخًا لاحقًا';

  @override
  String bfEFar(Object n) {
    return 'اختر تاريخًا خلال $n يومًا';
  }

  @override
  String get bfEClosed => 'اختر تاريخًا أو فترة أخرى';

  @override
  String get bfESame => 'اختر يومًا غير التاريخ المفضل';

  @override
  String get bfEMap => 'الصق رابطًا من خرائط Google';

  @override
  String bfETooMany(Object n) {
    return 'اختر $n كحد أقصى';
  }

  @override
  String get bfEConsent => 'يرجى الموافقة للمتابعة';

  @override
  String get bfESlotTaken => 'اكتملت هذه الفترة للتو، فاختر فترة أخرى.';

  @override
  String get bfENotOffered => 'لا تقدم هذه الشركة إحدى الخدمات التي اخترتها.';

  @override
  String get bfEPriceChanged => 'تغيّر السعر، يرجى مراجعته والدفع مرة أخرى.';

  @override
  String get bfENoTimes => 'لا يتوفر فريق قريبًا، يرجى اختيار تاريخ.';

  @override
  String get bfEOutsideArea => 'هذا العنوان خارج المناطق التي تخدمها كليني.';

  @override
  String get bfSentE => 'تم استلام الطلب';

  @override
  String get bfSentTEst => 'نؤكد موعدك الآن';

  @override
  String get bfSentTQuote => 'عرض السعر في الطريق';

  @override
  String bfSentBEst(Object company, Object when) {
    return 'أُرسل الطلب إلى $company لموعد $when.';
  }

  @override
  String get bfSentBQuote =>
      'نراجع التفاصيل والصور، ثم نرسل لك عرض سعر توافق عليه في التطبيق.';

  @override
  String get bfSsTimeRun => 'تأكيد موعد الوصول';

  @override
  String bfSsTimeDone(Object time, Object date) {
    return 'الوصول $time، $date';
  }

  @override
  String get bfSsReview => 'مراجعة طلبك';

  @override
  String get bfSsQuoteRun => 'إعداد عرض السعر';

  @override
  String bfSsQuoteDone(Object v) {
    return 'عرض السعر جاهز: $v';
  }

  @override
  String get bfSsTeam => 'تعيين الفريق';

  @override
  String get bfQuoteT => 'عرض السعر';

  @override
  String bfQuoteValid(Object date) {
    return 'صالح حتى $date';
  }

  @override
  String get bfQuoteExpired =>
      'انتهت صلاحية عرض السعر، فأرسل طلبًا جديدًا أو اتصل بنا.';

  @override
  String get bfQuoteAccept => 'الموافقة على عرض السعر';

  @override
  String bfQuoteAcceptPay(Object v) {
    return 'موافقة ودفع $v';
  }

  @override
  String get bfQuoteDecline => 'رفض';

  @override
  String get bfQuoteNoteInspection => 'يؤكد الفني الأعمال في الموقع قبل البدء.';

  @override
  String get bfQuoteNoteReview => 'بناءً على التفاصيل والصور التي أرسلتها.';

  @override
  String bfQuotePayHow(Object how) {
    return 'طريقة الدفع: $how';
  }

  @override
  String get bfQuoteMaterials => 'مواد التنظيف';

  @override
  String get bfQuoteDeclineT => 'رفض عرض السعر؟';

  @override
  String get bfQuoteDeclineB => 'سيُغلق طلبك، ويمكنك إرسال طلب جديد في أي وقت.';

  @override
  String get bfQuoteDeclineWhy => 'هل تود إضافة شيء؟';

  @override
  String get bfQdPrice => 'السعر مرتفع';

  @override
  String get bfQdTime => 'الموعد لم يعد مناسبًا';

  @override
  String get bfQdOtherCo => 'اخترت جهة أخرى';

  @override
  String get bfQdNotNeeded => 'لم أعد بحاجة إليها';

  @override
  String get bfNotNow => 'ليس الآن';

  @override
  String get bfQuoteTotal => 'إجمالي عرض السعر';

  @override
  String get bfOpenMap => 'فتح في خرائط Google';

  @override
  String bfTimeOnSite(Object h) {
    return 'نحو $h في الموقع';
  }

  @override
  String get bfBilling => 'الفوترة';

  @override
  String get coErrQuoteExpired =>
      'انتهت صلاحية عرض السعر، فأرسل طلبًا جديدًا أو اتصل بنا.';

  @override
  String get coErrNoQuote => 'لم يعد عرض السعر هذا متاحًا.';

  @override
  String get bfQuoteAcceptedToast =>
      'تمت الموافقة على عرض السعر، ونؤكد موعدك الآن.';

  @override
  String get bfQuoteDeclinedToast => 'تم رفض عرض السعر';

  @override
  String bfQuoteWaiting(Object company) {
    return 'تُعدّ $company عرض السعر.';
  }

  @override
  String get bfQuoteDeclinedNote => 'رفضت عرض السعر هذا.';

  @override
  String bfPreferred(Object when) {
    return 'المفضل: $when';
  }

  @override
  String bfAltLine(Object date) {
    return 'التاريخ البديل: $date';
  }

  @override
  String bfArrival(Object time, Object h) {
    return 'الوصول $time · نحو $h';
  }

  @override
  String bfConfirming(Object company) {
    return 'تؤكد $company موعد الوصول بالضبط.';
  }

  @override
  String bfConfirmedAlt(Object company) {
    return 'كان يومك المفضل مكتملًا، فاستخدمت $company التاريخ البديل.';
  }

  @override
  String get bfAnswers => 'إجاباتك';

  @override
  String bfRepeats(Object f) {
    return 'التكرار: $f';
  }

  @override
  String bfRecurringNote(Object company) {
    return 'تؤكد $company معك كل زيارة في الحجز المتكرر.';
  }

  @override
  String get bfAttachments => 'الصور';

  @override
  String bfCompanyLine(Object company, Object tax) {
    return '$company · الرقم الضريبي $tax';
  }

  @override
  String bfTeamCompany(Object company) {
    return 'ترسل $company فريقها لهذه الزيارة.';
  }

  @override
  String get bfEstLabel => 'تقديري';

  @override
  String get bfNewWindow => 'الفترة الجديدة';

  @override
  String bfReschedNote(Object company) {
    return 'تؤكد $company موعد الوصول بالضبط من جديد، ويبقى السعر كما هو.';
  }

  @override
  String bfReschedCurrent(Object when) {
    return 'الموعد الحالي: $when';
  }

  @override
  String get bfReschedToast => 'تم طلب الموعد الجديد، وسنؤكد موعد الوصول.';

  @override
  String bfNextWindow(Object day, Object window) {
    return '$day · $window';
  }

  @override
  String get bfBookAgain => 'احجز مجددًا';

  @override
  String get bfUnitsLabel => 'وحدات';

  @override
  String coOfferCat(Object pct) {
    return 'خصم $pct% مع هذه الشركة';
  }

  @override
  String get coCatHint =>
      'اختر خدمة، ثم حدّد أنواعها والتاريخ والفترة في نموذج الحجز.';

  @override
  String get catCleaningSub => 'سعر تقديري حسب العقار، ثم تؤكد الشركة الموعد';

  @override
  String get catCleaningNote =>
      'اختر عدة أنواع من خدمة واحدة: فريق واحد ينفذها في زيارة واحدة بإجمالي واحد.';

  @override
  String get catMaintNote =>
      'صف المشكلة وأضف صورًا، فيصلك عرض سعر، ولا يُنفَّذ أي عمل قبل موافقتك.';

  @override
  String get stReceived => 'تم استلام الطلب';

  @override
  String get stUpdated => 'تم التحديث';

  @override
  String stLongUpdated(Object company) {
    return 'حدّثت $company هذا الحجز. اسحب للأسفل لرؤية آخر المستجدات.';
  }

  @override
  String get stReviewing => 'قيد المراجعة';

  @override
  String get stQuoteSent => 'تم إرسال عرض السعر';

  @override
  String get stQuoteAccepted => 'تمت الموافقة على العرض';

  @override
  String get stQuoteDeclined => 'تم رفض العرض';

  @override
  String stLongReceived(Object company) {
    return 'استلمنا طلبك، وتؤكد $company موعد الوصول بالضبط.';
  }

  @override
  String stLongReviewing(Object company) {
    return 'تراجع $company التفاصيل.';
  }

  @override
  String get stLongQuoteSent => 'عرض السعر جاهز، وافق عليه للمتابعة.';

  @override
  String get stLongQuoteAccepted => 'شكرًا لك، نؤكد الآن التاريخ والوقت.';

  @override
  String get stLongQuoteDeclined =>
      'رفضت عرض السعر، ويمكنك إرسال طلب جديد في أي وقت.';

  @override
  String get tlReceived => 'استلام الطلب';

  @override
  String tlReview(Object company) {
    return 'مراجعة $company';
  }

  @override
  String get tlQuote => 'عرض السعر';

  @override
  String get tlQuoteAccepted => 'الموافقة على العرض';

  @override
  String get tlConfirmed => 'تأكيد موعد الوصول';

  @override
  String get tlAssigned => 'تعيين الفريق';

  @override
  String get tlInProgress => 'العمل جارٍ';

  @override
  String get tlCompleted => 'الإنجاز';

  @override
  String get tlWait => 'التالي';

  @override
  String get tlRescheduled => 'تم تغيير الموعد';

  @override
  String tlNowReviewing(Object company) {
    return 'تراجع $company التفاصيل.';
  }

  @override
  String tlNowQuote(Object company) {
    return 'تُعدّ $company عرض السعر.';
  }

  @override
  String get tlNowAccept => 'وافق على عرض السعر للمتابعة.';

  @override
  String tlNowConfirm(Object company) {
    return 'تحدد $company موعد الوصول بالضبط.';
  }

  @override
  String tlArrives(String when) {
    return 'الوصول $when';
  }

  @override
  String tlNowAssign(Object company) {
    return 'تعيّن $company فريقك.';
  }

  @override
  String tlNowOwnTeam(Object company) {
    return 'ترسل $company فريقها في يوم الخدمة.';
  }

  @override
  String get tlNowWorking => 'جارٍ الآن.';

  @override
  String nRequestReceivedT(Object ref) {
    return 'استلمنا طلب الحجز $ref';
  }

  @override
  String nRequestReceivedB(Object svc, Object when, Object company) {
    return '$svc · $when. تؤكد $company موعد الوصول بالضبط قريبًا.';
  }

  @override
  String nRequestReceivedBQuote(Object svc, Object company) {
    return '$svc. تراجع $company التفاصيل وترسل لك عرض سعر.';
  }

  @override
  String get nTimeConfirmedT => 'تم تأكيد موعد الوصول';

  @override
  String nTimeConfirmedB(Object company, Object when, Object svc) {
    return 'تصل $company $when لخدمة $svc.';
  }

  @override
  String get nQuoteReadyT => 'عرض السعر جاهز';

  @override
  String nQuoteReadyB(Object svc, Object amount) {
    return '$svc: $amount. افتح الحجز للموافقة أو الرفض.';
  }

  @override
  String get nQuoteAcceptedT => 'تمت الموافقة على عرض السعر';

  @override
  String nQuoteAcceptedB(Object amount, Object svc) {
    return '$amount لخدمة $svc. نؤكد الآن موعد الوصول.';
  }

  @override
  String get nQuoteDeclinedT => 'تم رفض عرض السعر';

  @override
  String nQuoteDeclinedB(Object ref) {
    return 'أُغلق الطلب $ref، ويمكنك إرسال طلب جديد في أي وقت.';
  }

  @override
  String get heroSearch => 'ابحث عن خدمة أو شركة';

  @override
  String get showE => 'خدمات كليني';

  @override
  String get showT => 'التنظيف والصيانة';

  @override
  String get showCleaning => 'تنظيف';

  @override
  String get showMaint => 'صيانة';

  @override
  String showSlide(Object n, Object total) {
    return 'الشريحة $n من $total';
  }

  @override
  String get showBook => 'احجز';

  @override
  String get showQuote => 'يزورك فني أولًا ثم يصلك عرض سعر';

  @override
  String get catsE => 'الفئات';

  @override
  String get catsT => 'ما الذي تحتاجه؟';

  @override
  String catsNCo(int n, Object Cleany) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كليني و$n شركات',
      two: 'كليني وشركتان',
      one: 'كليني وشركة واحدة',
      zero: 'كليني',
    );
    return '$_temp0';
  }

  @override
  String get kcFromCleany => 'من كليني';

  @override
  String get kcFromPartners => 'من الشركات الشريكة';

  @override
  String get kcPartnersNone => 'تقدم كليني وحدها هذه الخدمة حاليًا.';

  @override
  String get kcBookCleany => 'احجز مع كليني';

  @override
  String get kcBookCo => 'احجز';

  @override
  String kcPriceEst(Object v) {
    return 'سعر تقديري أثناء الحجز، ابتداءً من $v لكل ساعة عمل';
  }

  @override
  String get kcPriceQuote => 'يزورك فني أولًا ثم عرض سعر للموافقة عليه';

  @override
  String get kcPriceSurvey => 'زيارة للموقع ثم عرض';

  @override
  String kcTypes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n خدمة',
      few: '$n خدمات',
      two: 'خدمتان',
      one: 'خدمة واحدة',
      zero: '$n خدمات',
    );
    return '$_temp0';
  }

  @override
  String get allServicesT => 'جميع خدمات كليني';

  @override
  String get gtkContinue => 'متابعة الحجز';

  @override
  String get gtkEstT => 'سعر تقديري أثناء التعبئة';

  @override
  String gtkEstB(Object v) {
    return 'حسب المساحة وعدد الغرف ودورات المياه، ابتداءً من $v لكل ساعة عمل، ويمكنك طلب عرض سعر بدلًا من ذلك.';
  }

  @override
  String get gtkMatT => 'مواد التنظيف اختيارية';

  @override
  String gtkMatB(Object v) {
    return 'استخدم موادك، أو يحضرها الفريق مقابل $v لكل ساعة عمل.';
  }

  @override
  String get gtkQuoteT => 'يزورك فني أولًا ثم يصلك عرض سعر';

  @override
  String get gtkQuoteB =>
      'صف العمل وأضف صورًا، ولا يُنفَّذ أي عمل قبل موافقتك على عرض السعر.';

  @override
  String get gtkSurveyT => 'زيارة للموقع ثم عرض';

  @override
  String get gtkSurveyB =>
      'لعمل لمرة واحدة أو لعقد شهري أو سنوي، ويُتفق معك على نطاق العمل أولًا.';

  @override
  String get gtkPhotosT => 'الصور تساعد';

  @override
  String gtkPhotosB(Object n) {
    return 'أضف حتى $n صور للمكان أو المشكلة.';
  }

  @override
  String get gtkTimeT => 'تختار الفترة المناسبة';

  @override
  String gtkTimeB(Object company) {
    return 'صباحًا أو ظهرًا أو مساءً، وتؤكد $company موعد الوصول بالضبط.';
  }

  @override
  String gtkPartnerT(Object company) {
    return 'فريق $company';
  }

  @override
  String get gtkPartnerCancelT => 'التغيير والإلغاء';

  @override
  String gtkPartnerCancelB(Object r, Object h, Object pct) {
    return 'يمكن تغيير الموعد حتى $r ساعة قبل البدء، والإلغاء بطلب: مجاني حتى $h ساعة قبل الموعد، و$pct% بعد ذلك.';
  }

  @override
  String get gtkTipResidentialCleaning =>
      'أخبرنا عن الحيوانات الأليفة والأغراض القابلة للكسر ليستعد الفريق.';

  @override
  String get gtkTipCommercialCleaning =>
      'يمكن أن تكون الزيارة مساءً بعد ساعات العمل.';

  @override
  String get gtkTipDeepCleaning =>
      'يستغرق التنظيف العميق وقتًا أطول: خصص 3 ساعات على الأقل وأفرغ الخزائن المراد تنظيفها.';

  @override
  String get gtkTipOfficeCleaning =>
      'يمكن ترتيب التنظيف قبل ساعات العمل أو بعدها.';

  @override
  String get gtkTipFacilityManagement =>
      'شارك المخططات أو قائمة المرافق إن وُجدت.';

  @override
  String get gtkTipAcMaintenance =>
      'احسب وحدات التكييف المراد فحصها ودوّن أي رمز عطل يظهر على الشاشة.';

  @override
  String get gtkTipElectricalMaintenance =>
      'إذا كانت هناك رائحة احتراق أو شرر، فافصل القاطع الرئيسي واختر «عاجل».';

  @override
  String get gtkTipPlumbing =>
      'في حال التسريب، أغلق محبس المياه حتى وصول السبّاك.';

  @override
  String get gtkTipGeneralRepairs =>
      'تساعد صور الضرر الفريق على إحضار الأدوات والمواد المناسبة.';

  @override
  String get gtkTipPestControl =>
      'أبعد الأطفال والحيوانات الأليفة والطعام عن الغرف المعالجة لبضع ساعات.';

  @override
  String get gtkTipOtherServices =>
      'أخبرنا بما تحتاجه في كلمات قليلة، وسنعود إليك بالتفاصيل.';

  @override
  String get naPopE => 'أقرب المواعيد المتاحة';

  @override
  String naPopT(Object svc) {
    return 'هل تحجز $svc قريبًا؟';
  }

  @override
  String naPopB(Object n) {
    return 'فترات متاحة خلال الأيام $n القادمة.';
  }

  @override
  String get naPopBook => 'احجز هذا الموعد';

  @override
  String naPopOffer(Object pct) {
    return 'خصم $pct% صباحًا';
  }

  @override
  String get tabSearch => 'البحث';

  @override
  String get searchT => 'البحث';

  @override
  String get searchPh => 'خدمات أو فئات أو شركات';

  @override
  String get searchClear => 'مسح البحث';

  @override
  String get searchRecent => 'عمليات البحث الأخيرة';

  @override
  String get searchRecentClear => 'مسح';

  @override
  String get searchPopular => 'عمليات بحث شائعة';

  @override
  String get searchBrowse => 'تصفح الفئات';

  @override
  String get searchServices => 'الخدمات';

  @override
  String get searchCategories => 'الفئات';

  @override
  String searchNoneT(Object q) {
    return 'لا توجد نتائج لـ«$q»';
  }

  @override
  String get searchNoneB =>
      'جرّب كلمة أخرى، مثل تنظيف أو مكيف أو اسم شركة، أو تصفح الفئات.';

  @override
  String searchByPartners(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'من $n شركات شريكة',
      two: 'من شركتين شريكتين',
      one: 'من شركة شريكة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get inboxNotifs => 'الإشعارات';

  @override
  String get inboxUpdates => 'العروض والأخبار';

  @override
  String get bkTabUpcoming => 'القادمة';

  @override
  String get bkTabActive => 'الجارية';

  @override
  String get bkTabPast => 'السابقة';

  @override
  String get noActiveT => 'لا توجد زيارات جارية الآن';

  @override
  String get noActiveB =>
      'في يوم الزيارة، بعد تعيين فريقك أو في طريقه أو أثناء العمل، تظهر الزيارة هنا.';

  @override
  String get bkArrived => 'وصل الفريق';

  @override
  String get bkToday => 'اليوم';

  @override
  String get demoJumpNext => 'الانتقال إلى زيارتي القادمة';

  @override
  String get demoJumpNextB =>
      'ينقل الوقت التجريبي إلى ما قبل زيارتك المؤكدة القادمة بعشر دقائق.';

  @override
  String get demoNoNext => 'لا توجد زيارة مؤكدة للانتقال إليها بعد.';

  @override
  String get tabShop => 'المتجر';

  @override
  String get tabShopNew => 'جديد';

  @override
  String get heroSearchShop => 'ابحث عن خدمة أو منتج';

  @override
  String get searchPhShop => 'خدمات أو منتجات أو شركات';

  @override
  String get searchProducts => 'المنتجات';

  @override
  String get searchShopCats => 'أقسام المتجر';

  @override
  String get shopT => 'متجر كليني';

  @override
  String get shopSub => 'كل ما يحتاجه منزلك ليبقى منعشًا.';

  @override
  String get spBannerE => 'جديد على كليني';

  @override
  String get spBannerT1 => 'تعرّف على';

  @override
  String get spShopNow => 'تسوّق الآن';

  @override
  String get spSearchPh => 'ابحث عن المنتجات';

  @override
  String get spSearchT => 'البحث في المتجر';

  @override
  String get spSearchNoneB => 'جرّب كلمة أخرى، أو تصفّح الأقسام.';

  @override
  String get spCollection => 'مجموعة كليني';

  @override
  String spFreeOver(Object v) {
    return 'توصيل مجاني للطلبات فوق $v';
  }

  @override
  String get spByCat => 'تسوّق حسب القسم';

  @override
  String get spBest => 'الأكثر مبيعًا';

  @override
  String get spAll => 'كل المنتجات';

  @override
  String get spYourOrders => 'طلباتك';

  @override
  String get spCategories => 'الأقسام';

  @override
  String get spProducts => 'المنتجات';

  @override
  String get spTrack => 'تتبّع';

  @override
  String spOrdersInProgress(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n طلبًا قيد التنفيذ',
      few: '$n طلبات قيد التنفيذ',
      two: 'طلبان قيد التنفيذ',
      one: 'طلب واحد قيد التنفيذ',
    );
    return '$_temp0';
  }

  @override
  String get spBrowse => 'تصفّح المتجر';

  @override
  String get spClosedT => 'المتجر مغلق حاليًا';

  @override
  String get spClosedB => 'سيفتح متجر كليني قريبًا، وطلباتك في حسابي › طلباتي.';

  @override
  String get spCart => 'سلتك';

  @override
  String spCartN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'سلتك، $n عنصرًا',
      few: 'سلتك، $n عناصر',
      two: 'سلتك، عنصران',
      one: 'سلتك، عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String spAddName(Object name) {
    return 'إضافة $name إلى السلة';
  }

  @override
  String spAdded(Object name) {
    return 'أُضيف $name إلى سلتك';
  }

  @override
  String spRemoved(Object name) {
    return 'أُزيل $name';
  }

  @override
  String get spIn => 'متوفر';

  @override
  String spInWhen(Object when) {
    return 'متوفر · يصل $when';
  }

  @override
  String spLeft(Object n) {
    return 'بقي $n فقط';
  }

  @override
  String get spOut => 'نفدت الكمية';

  @override
  String get spOutNote => 'نفدت كمية هذا المنتج، وسيتوفر قريبًا.';

  @override
  String get spHow => 'طريقة الاستخدام';

  @override
  String get spQty => 'الكمية';

  @override
  String spInCart(Object n) {
    return '$n في سلتك بالفعل';
  }

  @override
  String get spRelated => 'قد يعجبك أيضًا';

  @override
  String spAddCart(Object v) {
    return 'أضف إلى السلة · $v';
  }

  @override
  String get spMaxInCart => 'كل الكمية المتوفرة في سلتك';

  @override
  String get spCartEmptyT => 'سلتك فارغة';

  @override
  String get spCartEmptyB =>
      'أضف المنتجات التي يحتاجها منزلك، ونوصلها إلى بابك.';

  @override
  String spToFree(Object v) {
    return 'أضف $v للحصول على توصيل مجاني';
  }

  @override
  String get spFreeYes => 'التوصيل مجاني لهذا الطلب';

  @override
  String get spDelivery => 'التوصيل';

  @override
  String get spFree => 'مجاني';

  @override
  String spFeeNote(Object fee, Object v) {
    return 'رسوم التوصيل $fee، ومجانًا عند شراء منتجات بقيمة $v أو أكثر. نتحقق من الأسعار مرة أخرى عند تأكيد الطلب.';
  }

  @override
  String get spCheckout => 'إتمام الطلب';

  @override
  String get spYourCart => 'سلتك';

  @override
  String get spNoWindows => 'لا توجد مواعيد توصيل هذا الأسبوع';

  @override
  String get spPickAddress => 'اختر عنوانًا بالأسفل';

  @override
  String get spDay => 'يوم التوصيل';

  @override
  String get spWindow => 'وقت التوصيل';

  @override
  String get spWinOpen => 'متاح';

  @override
  String get spWinShut => 'مغلق';

  @override
  String spWinFri(Object time) {
    return 'من $time';
  }

  @override
  String spWinFriday(Object time) {
    return 'نوصل أيام الجمعة ابتداءً من $time.';
  }

  @override
  String get spWinClosed =>
      'أُغلقت الطلبات لهذا الموعد. يُرجى اختيار موعد آخر.';

  @override
  String get spWithVisit => 'مع زيارة كليني القادمة';

  @override
  String spWithVisitB(Object when, Object time) {
    return '$when · يحضره الفريق في $time';
  }

  @override
  String spWithVisitWhen(Object when) {
    return 'مع زيارتك · $when';
  }

  @override
  String get spAddress => 'التوصيل إلى';

  @override
  String spVisitAddress(Object addr) {
    return 'يحضره الفريق إلى زيارتك في $addr.';
  }

  @override
  String get spPayment => 'الدفع';

  @override
  String get spPayOnline => 'دفع إلكتروني';

  @override
  String get spPayCard => 'بطاقة عند الاستلام';

  @override
  String get spPayCash => 'نقدًا عند الاستلام';

  @override
  String get spPayOnlineB =>
      'ادفع بالبطاقة الآن، وتؤكد كليني الدفع مع البنك قبل تأكيد طلبك.';

  @override
  String get spPayCardB => 'ادفع بالبطاقة للسائق عند وصول طلبك.';

  @override
  String get spPayCardVisitB => 'ادفع بالبطاقة لفريقك عند إحضار طلبك.';

  @override
  String get spPayCashB => 'ادفع نقدًا عند وصول طلبك.';

  @override
  String spPlace(Object v) {
    return 'تأكيد الطلب · $v';
  }

  @override
  String get spPayT => 'ادفع قيمة طلبك';

  @override
  String spPaySub(Object n) {
    return 'متجر كليني · $n';
  }

  @override
  String get spPayStep => 'تأكيد طلبك';

  @override
  String spELeft(Object n) {
    return 'بقي $n فقط في المخزون.';
  }

  @override
  String get spEOut => 'نفدت كمية هذا المنتج.';

  @override
  String spEMaxQty(Object n) {
    return 'يمكنك طلب $n قطع كحد أقصى من المنتج الواحد.';
  }

  @override
  String get spEShopClosed => 'المتجر مغلق حاليًا.';

  @override
  String get spEPriceChanged => 'تغيّر الإجمالي، فراجعه وأكّد الطلب مرة أخرى.';

  @override
  String get spEWindowClosed => 'انتهى موعد التوصيل هذا، فاختر موعدًا آخر.';

  @override
  String get spEVisitUnavailable =>
      'تغيّرت زيارتك، فاختر موعد توصيل بدلًا منها.';

  @override
  String get spECartEmpty => 'سلتك فارغة.';

  @override
  String get spETooLate => 'تم تجهيز طلبك، فلم يعد بالإمكان إلغاؤه.';

  @override
  String get spENoAddress => 'اختر عنوان توصيل طلبك.';

  @override
  String get spEOutsideArea => 'لا توصّل كليني إلى هذا العنوان بعد.';

  @override
  String get spECardDeclined =>
      'رفض البنك هذه البطاقة. جرّب بطاقة أخرى أو ادفع عند الاستلام.';

  @override
  String get spECardInvalid => 'تحقق من رقم البطاقة.';

  @override
  String get coErrOutOfStock => 'لم يعد أحد منتجات سلتك متوفرًا، فراجع سلتك.';

  @override
  String get coErrPriceChanged =>
      'تغيّر الإجمالي، فراجعه وأكّد الطلب مرة أخرى.';

  @override
  String get coErrWindowClosed => 'انتهى موعد التوصيل هذا، فاختر موعدًا آخر.';

  @override
  String get coErrVisitUnavailable =>
      'تغيّرت زيارتك، فاختر موعد توصيل بدلًا منها.';

  @override
  String get coErrCartEmpty => 'سلتك فارغة.';

  @override
  String get coErrShopClosed => 'المتجر مغلق حاليًا.';

  @override
  String get spPlacedT => 'تم تأكيد الطلب';

  @override
  String spPlacedB(Object when) {
    return 'يصل $when، وسنُعلمك عندما يكون في الطريق.';
  }

  @override
  String spPlacedBVisit(Object when, Object time) {
    return 'يحضره فريقك إلى زيارتك يوم $when في $time.';
  }

  @override
  String get spPayCashDue => 'نقدًا عند الاستلام';

  @override
  String get spPayCardDue => 'بطاقة عند الاستلام';

  @override
  String get spTrackOrder => 'تتبّع الطلب';

  @override
  String get spKeepShopping => 'متابعة التسوق';

  @override
  String get spMyOrders => 'طلباتي';

  @override
  String get spMyOrdersB => 'طلباتك من متجر كليني.';

  @override
  String get spOrdersNoneT => 'لا توجد طلبات بعد';

  @override
  String get spOrdersNoneB => 'تظهر طلباتك من متجر كليني هنا.';

  @override
  String get spOrderNone => 'هذا الطلب غير موجود في حسابك';

  @override
  String spDeliveredOn(Object when) {
    return 'وصل $when';
  }

  @override
  String spCancelledOn(Object when) {
    return 'أُلغي $when';
  }

  @override
  String get spStPlaced => 'تم تقديم الطلب';

  @override
  String get spStUpdated => 'تم تحديث الطلب';

  @override
  String get spStConfirmed => 'تم تأكيد الطلب';

  @override
  String get spStPacked => 'تم التجهيز';

  @override
  String get spStOutForDelivery => 'في الطريق إليك';

  @override
  String get spStDelivered => 'تم التوصيل';

  @override
  String get spStCancelled => 'ملغى';

  @override
  String get spStWithTeam => 'مع فريق كليني';

  @override
  String get spStDeliveredVisit => 'وصل مع زيارتك';

  @override
  String get spOnWay => 'في الطريق';

  @override
  String spOrderRef(Object ref) {
    return 'الطلب $ref';
  }

  @override
  String spEta(Object when) {
    return 'يصل $when';
  }

  @override
  String spEtaB(Object where) {
    return 'يُوصَّل إلى $where';
  }

  @override
  String spEtaVisit(Object when, Object time) {
    return 'مع زيارتك $when في $time';
  }

  @override
  String spEtaVisitB(Object where) {
    return 'يحضره فريق كليني إلى $where';
  }

  @override
  String get spEtaLate => 'متأخر قليلًا: في الطريق إليك بأسرع وقت';

  @override
  String spEtaDelivered(Object when) {
    return 'وصل $when';
  }

  @override
  String get spEtaCancelled => 'أُلغي هذا الطلب';

  @override
  String get spTlPaid => 'مدفوع إلكترونيًا';

  @override
  String get spTlDue => 'الدفع عند الاستلام';

  @override
  String get spTlPackedSoon => 'في مستودع كليني';

  @override
  String spTlOutWhen(Object when) {
    return 'ينطلق السائق $when';
  }

  @override
  String get spTlRunningLate => 'متأخر عن موعده';

  @override
  String spTlWithTeam(Object when) {
    return 'يستلمه فريقك للزيارة $when';
  }

  @override
  String spTlAtVisit(Object when) {
    return '$when';
  }

  @override
  String spMovedNote(Object ref, Object when) {
    return 'أُلغيت زيارتك $ref، فأصبح طلبك يصل $when.';
  }

  @override
  String get spPaidOnline => 'مدفوع إلكترونيًا';

  @override
  String get spPaidCash => 'دُفع نقدًا عند الاستلام';

  @override
  String get spPaidCard => 'دُفع بالبطاقة عند الاستلام';

  @override
  String get spPayVoid => 'لا يوجد مبلغ مستحق';

  @override
  String spRefunded(Object v) {
    return 'استُرد $v إلى بطاقتك';
  }

  @override
  String get spCancel => 'إلغاء الطلب';

  @override
  String get spCancelT => 'إلغاء هذا الطلب؟';

  @override
  String get spCancelB => 'لم يُجهَّز طلبك بعد، فيمكنك إلغاؤه دون أي رسوم.';

  @override
  String spCancelBRefund(Object v) {
    return 'لم يُجهَّز طلبك بعد، وسنعيد $v إلى بطاقتك.';
  }

  @override
  String get spCancelYes => 'إلغاء الطلب';

  @override
  String get spCancelNo => 'الاحتفاظ بطلبي';

  @override
  String get spCancelledToast => 'تم إلغاء الطلب';

  @override
  String get spBuyAgain => 'اشترِ مرة أخرى';

  @override
  String spAgainDone(Object n) {
    return 'أُضيف $n إلى سلتك';
  }

  @override
  String get spHelp => 'مساعدة بشأن هذا الطلب';

  @override
  String get spReceipt => 'الإيصال';

  @override
  String get spRPlaced => 'تاريخ الطلب';

  @override
  String get spRPayment => 'الدفع';

  @override
  String get spRStatus => 'الحالة';

  @override
  String get spRNo => 'رقم الإيصال';

  @override
  String get spRTo => 'العنوان';

  @override
  String get spRPayPaid => 'مدفوع';

  @override
  String get spRPayDue => 'مستحق عند الاستلام';

  @override
  String get spRPayCollected => 'دُفع عند الاستلام';

  @override
  String get spRPayRefunded => 'مسترد';

  @override
  String get spRPayVoid => 'ملغى';

  @override
  String get spFreshT => 'حافظ على النظافة بين الزيارات';

  @override
  String get spFreshB => 'المنتجات التي يستخدمها فريقنا، تصلك إلى بابك.';

  @override
  String get spFreshGo => 'تسوّق الأساسيات';

  @override
  String get gateTShop => 'سجّل الدخول لتأكيد طلبك';

  @override
  String get gateShop1 => 'نحتفظ بسلتك';

  @override
  String get gateShop2 => 'التوصيل إلى عناوينك المحفوظة';

  @override
  String get nfShop => 'المتجر';

  @override
  String get nShopPlacedT => 'تم تأكيد طلبك';

  @override
  String nShopPlacedB(Object ref, Object when) {
    return 'يصل الطلب $ref $when.';
  }

  @override
  String nShopPlacedBVisit(Object ref, Object when) {
    return 'يأتي الطلب $ref مع زيارتك $when.';
  }

  @override
  String get nShopPackedT => 'تم تجهيز طلبك';

  @override
  String nShopPackedB(Object ref, Object when) {
    return 'الطلب $ref جاهز، ويصل $when.';
  }

  @override
  String nShopPackedBVisit(Object ref, Object when) {
    return 'الطلب $ref جاهز ليحضره فريقك $when.';
  }

  @override
  String get nShopOutT => 'طلبك في الطريق';

  @override
  String get nShopOutTVisit => 'طلبك مع فريقك';

  @override
  String nShopOutB(Object when) {
    return 'يصل $when.';
  }

  @override
  String nShopOutBVisit(Object ref) {
    return 'يحضرون الطلب $ref إلى زيارتك.';
  }

  @override
  String get nShopDeliveredT => 'وصل طلبك';

  @override
  String nShopDeliveredB(Object ref) {
    return 'وصل الطلب $ref، استمتع بمنزل منعش.';
  }

  @override
  String get nShopCancelledT => 'تم إلغاء الطلب';

  @override
  String nShopCancelledB(Object ref) {
    return 'أُلغي الطلب $ref.';
  }

  @override
  String nShopRefundNote(Object amount) {
    return 'سيُعاد $amount إلى بطاقتك.';
  }

  @override
  String get nShopMovedT => 'تغيّر موعد التوصيل';

  @override
  String nShopMovedB(Object ref, Object when) {
    return 'أُلغيت زيارتك، فأصبح الطلب $ref يصل $when.';
  }

  @override
  String get dcShop => 'متجر كليني';

  @override
  String get dcShopOn => 'تبويب المتجر';

  @override
  String get dcShopBanner => 'لافتة الرئيسية';

  @override
  String get dcShopFee => 'رسوم التوصيل';

  @override
  String get dcShopFree => 'مجاني من';

  @override
  String get dcShopOrder => 'آخر طلب';

  @override
  String get dcShopNone => 'لا توجد طلبات بعد، اطلب من التطبيق.';

  @override
  String get dcShopTo => 'انقل إلى';

  @override
  String get dcShopPacked => 'تم التجهيز';

  @override
  String get dcShopOut => 'في الطريق';

  @override
  String get dcShopDelivered => 'تم التوصيل';

  @override
  String get dcShopJump => 'الانتقال إلى موعد التوصيل';

  @override
  String get dcShopStock => 'المخزون';

  @override
  String get dcShopMarkOut => 'نفاد الكمية';

  @override
  String get dcShopRestock => 'إعادة التوفير';

  @override
  String get dcShopDone => 'تم تحديث حالة الطلب';

  @override
  String stLongAssigned(Object names, Object time) {
    return 'فريقك: $names. موعد الوصول $time.';
  }

  @override
  String stLongAssignedTeam(Object time) {
    return 'موعد وصول الفريق $time.';
  }

  @override
  String get coFeatured => 'شركة مميزة';

  @override
  String get coNotListed => 'لا تستقبل هذه الشركة حجوزات على كليني حاليًا.';

  @override
  String get pwRulesHint =>
      'من 8 إلى 72 حرفًا، تتضمن حرفًا كبيرًا وحرفًا صغيرًا ورقمًا ورمزًا.';

  @override
  String get delNowB =>
      'يُحذف حسابك فورًا: يتم تسجيل خروجك من جميع الأجهزة ولن تتمكن من تسجيل الدخول به مجددًا.';

  @override
  String get delNowConfirm => 'أفهم أنه لا يمكن التراجع عن ذلك.';

  @override
  String get delNowPasswordHint => 'أدخل كلمة المرور للتأكيد.';

  @override
  String get delReasonLabel => 'لماذا تغادر؟ (اختياري)';

  @override
  String get deleteNow => 'حذف حسابي';

  @override
  String get accountDeleted => 'تم حذف حسابك';

  @override
  String get changeEmailT => 'تغيير بريدك الإلكتروني';

  @override
  String get changePhoneT => 'تغيير رقم جوالك';

  @override
  String get newEmail => 'البريد الإلكتروني الجديد';

  @override
  String get newMobile => 'رقم الجوال الجديد';

  @override
  String codeSentToDest(String dest) {
    return 'أدخل الرمز المكوّن من 6 أرقام الذي أرسلناه إلى $dest.';
  }

  @override
  String get emailUpdated => 'تم تحديث البريد الإلكتروني';

  @override
  String get phoneUpdated => 'تم تحديث رقم الجوال';

  @override
  String get contactChangeHint => 'سنرسل رمزًا لتأكيد الجديد.';

  @override
  String lastSeenOn(String date) {
    return 'آخر ظهور $date';
  }

  @override
  String get devicesNote => 'تغيير كلمة المرور يسجّل خروجك من أجهزتك الأخرى.';

  @override
  String get npApiEmpty =>
      'لا يوجد ما يمكن إيقافه حاليًا. تصلك دائمًا الرسائل الخاصة بحجوزاتك وحسابك.';

  @override
  String get feedbackT => 'إرسال ملاحظات';

  @override
  String get feedbackSub => 'أخبرنا بما ينجح وما لا ينجح.';

  @override
  String get fbIssue => 'الإبلاغ عن مشكلة';

  @override
  String get fbImprovement => 'اقتراح تحسين';

  @override
  String get fbGeneral => 'ملاحظات عامة';

  @override
  String get fbPh => 'ماذا تود أن تخبرنا؟';

  @override
  String get fbTooShort => 'اكتب 10 أحرف على الأقل.';

  @override
  String get fbSend => 'إرسال';

  @override
  String get fbThanks => 'شكرًا، وصلتنا ملاحظاتك';

  @override
  String get faqEmptyT => 'لا توجد أسئلة بعد';

  @override
  String get faqEmptyB =>
      'لا يزال فريقنا يكتب الإجابات. تواصل معنا وسنساعدك مباشرة.';

  @override
  String get contactTips => 'لرد أسرع';

  @override
  String get legalAcceptT => 'يرجى مراجعة شروطنا المحدّثة';

  @override
  String get legalAcceptB => 'وافق على المستندات أدناه لمواصلة استخدام كليني.';

  @override
  String get legalAccept => 'أوافق';

  @override
  String get legalRead => 'قراءة';

  @override
  String get reqUnavailableT => 'الطلبات غير متاحة بعد';

  @override
  String get reqUnavailableB =>
      'حاليًا، راسلنا عبر البريد الإلكتروني أو أرسل لنا ملاحظاتك وسنتابع الأمر.';

  @override
  String get rateUnavailableT => 'التقييمات غير متاحة بعد';

  @override
  String get rateUnavailableB =>
      'شكرًا لرغبتك في إخبارنا. يمكنك إرسال ملاحظاتك في الوقت الحالي.';

  @override
  String get updateT => 'إصدار جديد من كليني';

  @override
  String get updateRequiredT => 'يرجى تحديث كليني';

  @override
  String get updateRequiredB =>
      'لم يعد هذا الإصدار من التطبيق مدعومًا. حدّثه لمتابعة الحجز.';

  @override
  String get updateAvailableB => 'إصدار أحدث جاهز، مع آخر التحسينات.';

  @override
  String get updateNow => 'حدّث الآن';

  @override
  String get updateEyebrow => 'إصدار جديد';

  @override
  String get updateLater => 'لاحقًا';

  @override
  String get updateFreeNote => 'مجاني من متجر التطبيقات';

  @override
  String get updateBenefitBooking => 'حجز أسهل وأسلس';

  @override
  String get updateBenefitSpeed => 'أسرع وأكثر موثوقية';

  @override
  String get updateBenefitSecurity => 'آخر تحديثات الأمان';

  @override
  String get chooseLocationT => 'اختر موقعك';

  @override
  String get chooseLocationEmptyB =>
      'أضف عنوانك لنعرض لك الخدمات والمواعيد المتاحة في منطقتك.';

  @override
  String get showAllAddresses => 'عرض كل عناويني';

  @override
  String get addNewAddress => 'إضافة عنوان جديد';

  @override
  String get addrSetDefault => 'تعيين كافتراضي';

  @override
  String get addrMenuEdit => 'تعديل';

  @override
  String get addrMenuDelete => 'حذف';

  @override
  String get addrMore => 'خيارات أخرى';

  @override
  String get ctaUrl => 'اقرأ المزيد';

  @override
  String get tkConversation => 'الرسائل';

  @override
  String get tkFromCleany => 'كليني';

  @override
  String get tkFromYou => 'أنت';

  @override
  String get tkNoMessages => 'لا توجد ردود بعد. سيراسلك فريق كليني هنا.';

  @override
  String get tkReplyPh => 'اكتب إلى فريق كليني';

  @override
  String get tkReplySend => 'إرسال';

  @override
  String get tkReplyReopens => 'الكتابة مجددًا تعيد فتح هذا الطلب.';

  @override
  String get tkNewReply => 'رد جديد';

  @override
  String get errPasswordSame => 'اختر كلمة مرور جديدة مختلفة عن الحالية.';

  @override
  String get phoneAdd => 'أضف رقم جوالك';

  @override
  String get phoneAddHint => 'سنرسل لك رمزًا من 6 أرقام للتحقق منه.';

  @override
  String get contactLockedHint =>
      'تم التحقق منه. لا يمكن تغييره من التطبيق؛ تواصل مع الدعم إذا احتجت إلى تغييره.';

  @override
  String get phoneUseOther => 'استخدم رقمًا آخر';

  @override
  String get mapSearchT => 'ابحث عن عنوانك';

  @override
  String get mapSearchPh => 'ابحث عن مبنى أو شارع أو منطقة';

  @override
  String get mapDragHint => 'ابحث، أو حرّك الخريطة حتى يصبح الدبوس على مدخلك.';

  @override
  String get mapFinding => 'جارٍ تحديد العنوان…';

  @override
  String get mapNoResults => 'لم نعثر على أماكن في قطر';

  @override
  String get mapMyLocation => 'موقعي';

  @override
  String get mapLocationOff => 'فعّل الوصول إلى الموقع لاستخدام موقعك الحالي.';

  @override
  String get mapOutside =>
      'لا نخدم هذا الموقع بعد. حرّك الدبوس إلى عنوان في منطقة نغطيها.';

  @override
  String get mapPinNeeded => 'ضع الدبوس على عنوانك في الخريطة.';

  @override
  String get locOffT => 'خدمة الموقع متوقفة';

  @override
  String get locOffMsg => 'فعّل خدمات الموقع لتفتح الخريطة على موقعك الحالي.';

  @override
  String get locBlockedT => 'اسمح بالوصول إلى الموقع';

  @override
  String get locBlockedMsg =>
      'الوصول إلى الموقع متوقف لتطبيق Cleany. اسمح به من الإعدادات لتفتح الخريطة على موقعك وتحدد عنوانك بدقة.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get addrMakeDefault => 'العنوان الافتراضي';

  @override
  String get addrMakeDefaultSub => 'استخدم هذا العنوان أولاً عند الحجز.';

  @override
  String get addrIsDefault =>
      'هذا عنوانك الافتراضي. اجعل عنوانًا آخر افتراضيًا لتغييره.';

  @override
  String get emailAddHint =>
      'تم التحقق من رقم جوالك. سنرسل الآن رمزًا من 6 أرقام إلى بريدك الإلكتروني للتحقق منه.';

  @override
  String get emailUseOther => 'استخدم بريدًا آخر';

  @override
  String get emailAfterMobileHint =>
      'سنرسل رمزًا إلى بريدك للتحقق منه بعد التحقق من جوالك.';

  @override
  String get emailAdd => 'أضف بريدك الإلكتروني';

  @override
  String get emailAddProfileHint =>
      'سنرسل رمزًا من 6 أرقام إلى بريدك للتحقق منه.';

  @override
  String get spBestSeller => 'الأكثر مبيعًا';

  @override
  String get spLess => 'قطعة أقل';

  @override
  String get spMore => 'قطعة أخرى';

  @override
  String get spInCartNow => 'في سلتك';

  @override
  String spViewCart(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'عرض السلة · $n قطع',
      one: 'عرض السلة · قطعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get removeAddressT => 'حذف هذا العنوان؟';

  @override
  String get removeAddressB =>
      'لن يظهر عند الحجز، وتحتفظ الحجوزات السابقة بعنوانها.';

  @override
  String get multiCtaBNoMax => 'فريق واحد وموعد واحد وإجمالي واحد.';

  @override
  String get gtkMultiBNoMax =>
      'احجز عدة خدمات من كليني معًا: فريق واحد وموعد واحد وإجمالي واحد.';

  @override
  String get gtkSuppliesBNoRate =>
      'استخدم مستلزماتك، أو اطلب من الفريق إحضار المنتجات والمعدات. يظهر سعرها في التقدير.';

  @override
  String get gtkCancelBNoHours => 'غيّر الموعد من الحجوزات قبل البدء.';

  @override
  String get gtkPartnerCancelBNoHours =>
      'غيّر الموعد من الحجوزات قبل البدء. والإلغاء بطلب، ويعرض حجزك أي رسوم قبل إرساله.';

  @override
  String get coChangesCleanyNoHours => 'غيّر الموعد من الحجوزات قبل البدء.';

  @override
  String get coChangesPartnerNoHours =>
      'غيّر الموعد من الحجوزات قبل البدء. وللإلغاء أرسل طلبًا، ويعرض حجزك أي رسوم قبل إرساله.';

  @override
  String get reschedLateNoHours =>
      'اقترب موعد البدء ولا يمكن تغييره من هنا. يمكن لخدمة العملاء مساعدتك.';

  @override
  String policyPartnerFreeNoPct(Object company, Object when) {
    return 'للإلغاء أرسل طلبًا إلى $company. إذا قُبل قبل $when فلا رسوم، وبعده قد تُطبق رسوم.';
  }

  @override
  String crFeeAmount(Object company, Object fee) {
    return 'إذا قبلت $company تُطبق رسوم قيمتها $fee.';
  }

  @override
  String get vatLabel => 'ضريبة القيمة المضافة';

  @override
  String dayStartsAt(Object time) {
    return 'تبدأ الزيارات في هذا اليوم الساعة $time.';
  }

  @override
  String get errCodeExpired =>
      'انتهت صلاحية الرمز. اضغط «إعادة إرسال الرمز» للحصول على رمز جديد.';

  @override
  String get emailNotVerified => 'غير مؤكد';

  @override
  String get emailVerifyHint =>
      'أرسلنا رمزًا إلى هذا البريد. أدخله لتأكيد بريدك، أو اطلب رمزًا جديدًا.';

  @override
  String get emailEnterCode => 'إدخال الرمز';

  @override
  String get emailSendAgain => 'إرسال البريد مجددًا';

  @override
  String emailSentAgain(String email) {
    return 'أرسلنا رمزًا جديدًا إلى $email.';
  }

  @override
  String get confirmEmailT => 'أكّد بريدك الإلكتروني';

  @override
  String get emailConfirmed => 'تم تأكيد البريد الإلكتروني';

  @override
  String emailResendWait(int s) {
    return 'أرسلناه للتو. يمكنك إرساله مجددًا بعد $s ثانية.';
  }

  @override
  String get bfNoTeam => 'لا يوجد فريق متاح حينها';

  @override
  String get maintenanceT => 'كليني قيد الصيانة';

  @override
  String bfFreqWish(String f) {
    return '$f: تؤكده الشركة';
  }

  @override
  String bfFreqWishNote(String company) {
    return 'هذا الطلب لزيارة واحدة. ستتواصل معك $company لترتيب الزيارات المتكررة.';
  }

  @override
  String bfUploading(int n, int total, int pct) {
    return 'جارٍ إرسال الصور: $n من $total · $pct٪';
  }

  @override
  String bfUploadFailed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ملفات',
      one: 'ملف واحد',
    );
    return 'تم إرسال طلبك، لكن تعذّر رفع $_temp0.';
  }

  @override
  String bfImageBig(int mb) {
    return 'يمكن أن يصل حجم الصورة إلى $mb ميغابايت.';
  }

  @override
  String bfFilesBig(int mb) {
    return 'يمكن أن يصل حجم الصور معًا إلى $mb ميغابايت.';
  }

  @override
  String get quoteIssue => 'المشكلة';

  @override
  String get quoteWork => 'الأعمال المطلوبة';

  @override
  String get quoteMaterials => 'المواد';

  @override
  String get quoteParts => 'قطع الغيار';

  @override
  String get quoteLabour => 'أجرة العمل';

  @override
  String get quoteTakes => 'المدة المطلوبة';

  @override
  String daysN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get quoteExpiredT => 'انتهت صلاحية عرض السعر';

  @override
  String quoteExpiredB(String company) {
    return 'لم يعد بالإمكان قبوله. يمكن لـ$company أن ترسل لك عرضًا جديدًا.';
  }

  @override
  String get priceBreakdown => 'تفاصيل السعر';

  @override
  String get kvSubtotal => 'المجموع الفرعي';

  @override
  String get kvDiscount => 'الخصم';

  @override
  String payCollectedOf(String v, String total) {
    return 'تم تحصيل $v من $total';
  }

  @override
  String dueOutstandingB(String v) {
    return 'لا يزال مبلغ $v مستحقًا لهذه الزيارة. ادفعه للفريق أو تواصل مع الشركة.';
  }

  @override
  String dueLateFeeB(String v) {
    return 'رسوم إلغاء متأخر بقيمة $v مستحقة.';
  }

  @override
  String dueBy(String date) {
    return 'مستحق قبل $date';
  }

  @override
  String get inspectionT => 'المعاينة';

  @override
  String get finishPhotosT => 'صور العمل المنجز';

  @override
  String get videoLabel => 'فيديو';

  @override
  String cancelYourReason(String r) {
    return 'سببك: $r';
  }

  @override
  String cancelCompanyNote(String company, String note) {
    return 'ملاحظة $company: $note';
  }

  @override
  String cancelReasonLine(String r) {
    return 'السبب: $r';
  }

  @override
  String rateUntil(String date) {
    return 'يمكنك تقييم هذه الزيارة حتى $date.';
  }

  @override
  String get stVisitApproval => 'زيارة معاينة بانتظار موافقتك';

  @override
  String get stVisitApproved => 'تمت الموافقة على زيارة المعاينة';

  @override
  String get stVisitScheduled => 'تم حجز زيارة المعاينة';

  @override
  String get stInspected => 'تمت المعاينة';

  @override
  String stLongVisitApproval(String company) {
    return 'تعرض $company زيارة معاينة. وافق عليها للمتابعة.';
  }

  @override
  String stLongVisitApproved(String company) {
    return 'ستحجز $company زيارة المعاينة وتخبرك بموعدها.';
  }

  @override
  String stLongVisitScheduled(String company) {
    return 'حجزت $company زيارة معاينة للاطلاع على العمل وإعداد عرض السعر.';
  }

  @override
  String stLongInspected(String company) {
    return 'عاين الفني العمل، وتُعدّ $company عرض السعر الآن.';
  }

  @override
  String get tlVisitBooked => 'حجز زيارة المعاينة';

  @override
  String get tlInspected => 'تمت المعاينة';

  @override
  String get tlInspection => 'المعاينة';

  @override
  String tlNowVisit(String company) {
    return 'ستحجز $company زيارة معاينة';
  }

  @override
  String tlNowInspected(String company) {
    return 'تُعدّ $company عرض السعر';
  }

  @override
  String get siteVisitT => 'زيارة المعاينة';

  @override
  String siteVisitTech(String name) {
    return 'الفني: $name';
  }

  @override
  String bfNotesTooLong(int n) {
    return 'يمكن أن تصل تعليماتك وملاحظات الوصول معًا إلى $n حرف. يرجى اختصارها.';
  }

  @override
  String get upErrTooMany => 'يحتوي هذا الطلب على الحد الأقصى من الملفات.';

  @override
  String get upErrPhotoBig => 'هذه الصورة كبيرة جدًا.';

  @override
  String get upErrVideoBig => 'هذا الفيديو كبير جدًا.';

  @override
  String get upErrTotalBig => 'حجم الملفات معًا كبير جدًا.';

  @override
  String get upErrType =>
      'لا يمكن إرسال هذا النوع من الملفات. استخدم صورة JPG أو PNG أو WebP.';

  @override
  String get upErrClosed => 'لا يمكن إضافة ملفات بعد بدء العمل.';

  @override
  String get upErrFailed => 'تعذّر الإرسال. تحقق من اتصالك وحاول مجددًا.';

  @override
  String upFailedT(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'لم يُرسل $n ملفًا',
      few: 'لم تُرسل $n ملفات',
      two: 'لم يُرسل ملفان',
      one: 'لم يُرسل ملف واحد',
    );
    return '$_temp0';
  }

  @override
  String get upRetry => 'إعادة الإرسال';

  @override
  String get upSent => 'تم إرسال الملفات';

  @override
  String get photoUnreadable => 'تعذّرت قراءة صيغة هذه الصورة. اختر صورة أخرى.';

  @override
  String mbN(String n) {
    return '$n ميغابايت';
  }

  @override
  String get addrAccessNotes => 'ملاحظات الوصول';

  @override
  String get addrAccessNotesHint => 'تظهر للفريق في كل زيارة لهذا العنوان.';

  @override
  String get bfTeamBringsIt => 'يحضرها الفريق';

  @override
  String get bfTeamBringsThem => 'يحضرها الفريق';

  @override
  String get mediaAddT => 'إضافة صورة';

  @override
  String get mediaCamera => 'الكاميرا';

  @override
  String get mediaGallery => 'المعرض';

  @override
  String get mediaVideo => 'فيديو';

  @override
  String mediaCount(int n, int max) {
    return '$n من $max';
  }

  @override
  String mediaMaxReached(int max) {
    return 'الحد الأقصى $max: أُضيفت الأولى فقط.';
  }

  @override
  String spDriverOnWay(Object name) {
    return '$name في الطريق إليك';
  }

  @override
  String spDriverNamed(String name) {
    return 'السائق: $name';
  }

  @override
  String spDriverEta(Object name, Object min) {
    return '$name في الطريق إليك · حوالي $min دقيقة';
  }

  @override
  String spEtaByDriver(Object name, Object where) {
    return 'يوصله $name إلى $where';
  }

  @override
  String get spDeliveryPhotos => 'صور التوصيل';

  @override
  String spPayDue(Object v) {
    return 'المبلغ المستحق $v';
  }

  @override
  String spPayDueCash(Object v) {
    return 'المبلغ المستحق $v نقدًا';
  }

  @override
  String spCancelReason(Object reason) {
    return 'السبب: $reason';
  }

  @override
  String get spCancelledByYou => 'ألغيته أنت';

  @override
  String get spCancelledByCleany => 'ألغته كليني';

  @override
  String crAcceptedNoTime(Object company) {
    return 'قبلت $company طلبك.';
  }

  @override
  String reschedCancelPending(Object company) {
    return 'يمكنك تغيير الموعد بعد أن ترد $company على طلب الإلغاء.';
  }

  @override
  String get reschedClosed =>
      'لا يمكن تغيير موعد هذا الحجز في هذه المرحلة. يمكن لخدمة العملاء مساعدتك.';

  @override
  String get spEAlreadyCancelled => 'هذا الطلب ملغى بالفعل.';

  @override
  String get spECardOff => 'الدفع بالبطاقة غير متاح حاليًا. يُرجى الدفع نقدًا.';

  @override
  String get payShopOrder => 'طلب من متجر كليني';

  @override
  String rcptPaidParts(Object n) {
    return 'دُفع على $n دفعات';
  }

  @override
  String gatePay(Object methods) {
    return 'الدفع: $methods';
  }

  @override
  String get noneAvailableNoDays => 'لا توجد أوقات متاحة';

  @override
  String spMovedNoteFree(Object ref, Object when) {
    return 'أُلغيت زيارتك $ref، فأصبح طلبك يصل $when مع توصيل مجاني.';
  }

  @override
  String get msListT => 'المتاجر';

  @override
  String get msListSub => 'مستلزمات التنظيف والبيت من متاجر تثق بها.';

  @override
  String get msSearchPh => 'ابحث في المتاجر والمنتجات';

  @override
  String msSearchIn(Object shop) {
    return 'ابحث في $shop';
  }

  @override
  String get msAll => 'الكل';

  @override
  String get msFeatured => 'مميّزة';

  @override
  String get msAllShops => 'كل المتاجر';

  @override
  String msShopsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n متجر',
      many: '$n متجرًا',
      few: '$n متاجر',
      two: 'متجران',
      one: 'متجر واحد',
      zero: 'لا متاجر',
    );
    return '$_temp0';
  }

  @override
  String msEta(int min, int max) {
    return '$min–$max دقيقة';
  }

  @override
  String get msFreeDelivery => 'توصيل مجاني';

  @override
  String msFee(Object fee) {
    return 'التوصيل $fee';
  }

  @override
  String msFreeOver(Object amount) {
    return 'توصيل مجاني فوق $amount';
  }

  @override
  String msMinOrder(Object amount) {
    return 'الحد الأدنى للطلب $amount';
  }

  @override
  String msOpensAt(Object time) {
    return 'يفتح $time';
  }

  @override
  String get msClosed => 'مغلق';

  @override
  String msClosedNote(Object shop, Object time) {
    return '$shop مغلق الآن. يمكنك التصفح وتعبئة سلتك، ويبدأ الطلب الساعة $time.';
  }

  @override
  String msClosedNoteNoTime(Object shop) {
    return '$shop مغلق الآن. يمكنك التصفح وتعبئة سلتك.';
  }

  @override
  String get msEmptyT => 'لا توجد متاجر بعد';

  @override
  String get msEmptyB => 'ستظهر المتاجر هنا عند انضمامها إلى كليني.';

  @override
  String get msNoMatchT => 'لا توجد متاجر مطابقة';

  @override
  String get msNoMatchB => 'جرّب تصنيفًا آخر.';

  @override
  String get msNewBasketT => 'بدء سلة جديدة؟';

  @override
  String msNewBasketB(Object shop) {
    return 'سلتك فيها منتجات من $shop. إضافة هذا المنتج ستُفرغها.';
  }

  @override
  String msNewBasketReorderB(Object shop) {
    return 'سلتك فيها منتجات من $shop. إعادة هذا الطلب ستُفرغها.';
  }

  @override
  String get msOneShopNote => 'تحتوي السلة على منتجات من متجر واحد في كل مرة.';

  @override
  String get msClearAdd => 'أفرغ السلة وأضف';

  @override
  String get msClearReorder => 'أفرغ السلة وأعد الطلب';

  @override
  String get msKeep => 'أبقِ سلتي';

  @override
  String get msAnotherShop => 'متجر آخر';

  @override
  String get msViewBasket => 'عرض السلة';

  @override
  String msAddMore(Object amount) {
    return 'أضف $amount لتتمكن من الطلب';
  }

  @override
  String msFromShop(Object shop) {
    return 'من $shop';
  }

  @override
  String msItemsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n منتج',
      many: '$n منتجًا',
      few: '$n منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'لا منتجات',
    );
    return '$_temp0';
  }

  @override
  String get msSearchT => 'البحث';

  @override
  String get msRecent => 'عمليات البحث الأخيرة';

  @override
  String get msClearRecent => 'مسح';

  @override
  String get msShops => 'المتاجر';

  @override
  String get msProducts => 'المنتجات';

  @override
  String msNoResultsT(Object q) {
    return 'لا نتائج لـ «$q»';
  }

  @override
  String get msNoResultsB => 'تحقّق من الكتابة، أو جرّب أحد هذه:';

  @override
  String get msTypeMore => 'اكتب حرفين على الأقل.';

  @override
  String msOffPct(int n) {
    return '−$n%';
  }

  @override
  String get msCartOther => 'سلتك فيها منتجات من متجر آخر.';

  @override
  String msEMinOrder(Object amount) {
    return 'الحد الأدنى للطلب في هذا المتجر $amount.';
  }

  @override
  String msBasketFrom(Object shop) {
    return 'سلتك من $shop';
  }

  @override
  String get msPromo => 'عرض';

  @override
  String msOpenShop(Object shop) {
    return 'افتح $shop';
  }

  @override
  String get msDeliverTo => 'التوصيل إلى';

  @override
  String get msSetAddress => 'حدّد عنوانك';

  @override
  String get msSearchAllPh => 'ابحث عن منظفات، علامات، متاجر…';

  @override
  String get msBigBrands => 'علامات كبرى قريبة منك';

  @override
  String get msFilterOffers => 'عروض';

  @override
  String get msFilterFast => 'أقل من 30 دقيقة';

  @override
  String msOpenNow(int n) {
    return '$n مفتوح الآن';
  }

  @override
  String msBranchKm(Object branch, Object km) {
    return 'فرع $branch · $km كم';
  }

  @override
  String msBranchOnly(Object branch) {
    return 'فرع $branch';
  }

  @override
  String msServing(Object branch) {
    return 'فرع $branch · يخدم منطقتك';
  }

  @override
  String msOpensTomorrowAt(Object time) {
    return 'يفتح غدًا الساعة $time';
  }

  @override
  String msOpensAtTime(Object time) {
    return 'يفتح الساعة $time';
  }

  @override
  String get msDeliveryTime => 'مدة التوصيل';

  @override
  String get msDeliveryFeeT => 'رسوم التوصيل';

  @override
  String get msMinOrderT => 'الحد الأدنى للطلب';

  @override
  String get msFree => 'مجاني';

  @override
  String get msNone => 'لا يوجد';

  @override
  String get msShopByCats => 'تسوّق حسب الفئات';

  @override
  String get msBestNear => 'الأكثر مبيعًا بالقرب منك';

  @override
  String get msSortBy => 'ترتيب حسب';

  @override
  String get msSortRecommended => 'المميّز';

  @override
  String get msSortPriceAsc => 'السعر: من الأقل إلى الأعلى';

  @override
  String get msSortPriceDesc => 'السعر: من الأعلى إلى الأقل';

  @override
  String get msSortName => 'الاسم: أ–ي';

  @override
  String get msSortBestSellers => 'الأكثر مبيعًا';

  @override
  String get msSortNewest => 'الأحدث';

  @override
  String get msBestSellerTag => 'الأكثر مبيعًا';

  @override
  String get msViewCart => 'عرض السلة';

  @override
  String get msCartT => 'السلة';

  @override
  String get msPaySummary => 'ملخص الدفع';

  @override
  String get msCartTotal => 'مجموع السلة';

  @override
  String get msDiscount => 'الخصم';

  @override
  String get msTotalAmount => 'المبلغ الإجمالي';

  @override
  String get msCheckoutBtn => 'إتمام الطلب';

  @override
  String get msFeeHelp => 'عن رسوم التوصيل';

  @override
  String get msReadFees => 'اقرأ عن الرسوم';

  @override
  String get msGotIt => 'فهمت';

  @override
  String msDeliverToKind(Object kind) {
    return 'التوصيل إلى · $kind';
  }

  @override
  String get msChange => 'تغيير';

  @override
  String get msDelivery => 'التوصيل';

  @override
  String msArriving(int min, int max) {
    return 'يصل خلال $min–$max دقيقة';
  }

  @override
  String get msPayWith => 'الدفع عبر';

  @override
  String get msCash => 'نقدًا';

  @override
  String get msCashSub => 'ادفع للمندوب عند التوصيل';

  @override
  String get msPlaceOrder => 'تأكيد الطلب';

  @override
  String get msSearchingAll => 'البحث في كل المتاجر';

  @override
  String msSearchingIn(Object name) {
    return 'البحث في $name فقط';
  }

  @override
  String get msStoreH => 'المتجر';

  @override
  String msItemsFrom(Object store) {
    return 'منتجات من $store';
  }

  @override
  String get msOtherMarts => 'متاجر أخرى قريبة منك';

  @override
  String msFoundIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'موجود في $n متجرًا قريبًا منك',
      few: 'موجود في $n متاجر قريبة منك',
      two: 'موجود في متجرين قريبين منك',
      one: 'موجود في متجر واحد قريب منك',
    );
    return '$_temp0';
  }

  @override
  String get msViewStore => 'عرض المتجر';

  @override
  String msBranchT(Object branch) {
    return 'الانتقال إلى فرع $branch؟';
  }

  @override
  String msBranchB(Object store, Object old, Object branch) {
    return 'فرع $old من $store لا يوصّل إلى هذا العنوان. ستُفرغ سلتك وستتسوّق من فرع $branch.';
  }

  @override
  String get msBranchGoneT => 'تغيير عنوان التوصيل؟';

  @override
  String msBranchGoneB(Object store) {
    return '$store لا يوصّل إلى هذا العنوان. ستُفرغ سلتك.';
  }

  @override
  String get msBranchYes => 'أفرغ السلة وانتقل';

  @override
  String get msBranchNo => 'أبقِ العنوان الحالي';

  @override
  String get msAddressT => 'عنوان التوصيل';

  @override
  String get msAddAddress => 'إضافة عنوان جديد';

  @override
  String get msCartEmptyB => 'أضف منتجات من أحد المتاجر لتظهر هنا.';

  @override
  String get msBrowseStores => 'تصفّح المتاجر';

  @override
  String get trkHeadingStore => 'في الطريق إلى المتجر';

  @override
  String get trkHeadingYou => 'في الطريق إليك';

  @override
  String trkArrivesIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'يصل خلال $n دقيقة',
      few: 'يصل خلال $n دقائق',
      two: 'يصل خلال دقيقتين',
      one: 'يصل خلال دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get trkAccepted => 'تم قبول الطلب';

  @override
  String get trkPacking => 'جارٍ تجهيز طلبك';

  @override
  String get trkPickedUp => 'تم الاستلام';

  @override
  String trkEta(Object range) {
    return 'الوصول المتوقع $range';
  }

  @override
  String trkEtaUpdated(Object range) {
    return 'موعد الوصول المحدّث $range';
  }

  @override
  String trkEtaOriginal(Object range) {
    return 'الموعد السابق $range';
  }

  @override
  String get trkStepAccepted => 'مقبول';

  @override
  String get trkStepPacking => 'التجهيز';

  @override
  String get trkStepOnWay => 'في الطريق';

  @override
  String get trkStepDelivered => 'تم التوصيل';

  @override
  String get trkCall => 'اتصال';

  @override
  String trkCallName(Object name) {
    return 'اتصل بـ$name';
  }

  @override
  String trkDeliverTo(Object label) {
    return 'التوصيل إلى $label';
  }

  @override
  String trkMoreItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n منتجًا آخر',
      few: '$n منتجات أخرى',
      two: 'منتجان آخران',
      one: 'منتج آخر',
    );
    return '$_temp0';
  }

  @override
  String get trkFewerItems => 'عرض أقل';

  @override
  String get trkOrderSummary => 'ملخص الطلب';

  @override
  String get trkRecenter => 'إعادة توسيط الخريطة';

  @override
  String get trkPaidCash => 'الدفع نقدًا عند التوصيل';

  @override
  String get trkCourier => 'المندوب';

  @override
  String get msNotHere => 'لا يوصّل إلى عنوانك';

  @override
  String get msNowClosed => 'المتجر مغلق الآن: يمكنك الطلب عند فتحه.';

  @override
  String get msNowNotHere => 'هذا المتجر لا يوصّل إلى عنوانك.';

  @override
  String get msNowNotOffered => 'هذا المتجر لا يوفّر التوصيل الفوري.';

  @override
  String get rtReturnItems => 'إرجاع منتجات';

  @override
  String get rtWhich => 'أي المنتجات؟';

  @override
  String get rtWhy => 'ما المشكلة؟';

  @override
  String get rtPhotos => 'صور المشكلة';

  @override
  String get rtPhotosNeeded => 'أضف صورة واحدة على الأقل.';

  @override
  String get rtNote => 'هل تريد إضافة شيء؟ (اختياري)';

  @override
  String get rtSubmit => 'إرسال طلب الإرجاع';

  @override
  String get rtSent => 'تم طلب الإرجاع';

  @override
  String get rtMyReturns => 'طلبات الإرجاع';

  @override
  String get rtNoneT => 'لا توجد طلبات إرجاع';

  @override
  String get rtNoneB => 'تظهر هنا طلبات الإرجاع التي تقدّمها.';

  @override
  String get rtMoneyBack => 'المبلغ المسترد';

  @override
  String get rtMoneyCash => 'نقدًا عند استلام المنتجات';

  @override
  String rtDeliveryBack(Object amount) {
    return 'يشمل رسوم التوصيل $amount';
  }

  @override
  String get rtShopDecision => 'رد المتجر';

  @override
  String get rtCleanyDecision => 'قرار كليني';

  @override
  String get rtWithCleany => 'كليني تراجع الطلب.';

  @override
  String get rtEscalate => 'اطلب مراجعة من كليني';

  @override
  String rtEscalateUntil(Object date) {
    return 'يمكنك طلب مراجعة كليني حتى $date.';
  }

  @override
  String get rtEscalateNote => 'أخبرنا بالسبب (اختياري)';

  @override
  String get rtEscalated => 'أُرسل إلى كليني';

  @override
  String get rtCancel => 'إلغاء الإرجاع';

  @override
  String get rtCancelT => 'إلغاء طلب الإرجاع؟';

  @override
  String get rtCancelB => 'تبقى المنتجات معك ولن يُسترد أي مبلغ.';

  @override
  String get rtKeep => 'أبقِه';

  @override
  String get rtCancelled => 'أُلغي طلب الإرجاع';

  @override
  String rtCollector(Object name) {
    return 'يستلمها $name';
  }

  @override
  String get rtUpdates => 'التحديثات';

  @override
  String rtUntil(Object date) {
    return 'الإرجاع متاح حتى $date';
  }

  @override
  String get rtPickItems => 'اختر منتجًا واحدًا على الأقل.';

  @override
  String get rtPickReason => 'اختر سببًا.';

  @override
  String rtReturnRef(Object ref) {
    return 'إرجاع $ref';
  }

  @override
  String get srAboutOrder => 'أي طلب';

  @override
  String get srChooseOrder => 'اختر الطلب';

  @override
  String get srNoOrders => 'لا توجد طلبات من متجر كليني بعد.';

  @override
  String get msSearchStoresPh => 'ابحث عن متجر';

  @override
  String msClosesAt(Object time) {
    return 'يغلق الساعة $time';
  }

  @override
  String msOpenUntil(Object time) {
    return 'مفتوح · حتى $time';
  }

  @override
  String get msOpenShort => 'مفتوح';

  @override
  String msClosedOpens(Object when) {
    return 'مغلق · يفتح $when';
  }

  @override
  String msClosedNowOpens(Object when) {
    return 'مغلق الآن · يفتح $when';
  }
}
