// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get platformTagline => 'منصة إدارة الجيم واللياقة';

  @override
  String get memberSignIn => 'تسجيل دخول العضو';

  @override
  String get signInHint =>
      'استخدم اسم المستخدم وكلمة المرور اللذين أرسلهما لك الجيم على واتساب.';

  @override
  String get usernameLabel => 'اسم المستخدم';

  @override
  String get usernameRequired => 'اسم المستخدم مطلوب';

  @override
  String get usernameFormat =>
      'استخدم اسم المستخدم الموجود في رسالة واتساب، مثل gym.1024 أو gym.g512';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get forgotPassword =>
      'نسيت كلمة المرور؟ اطلب من استقبال الجيم إرسال كلمة مرور جديدة.';

  @override
  String copyright(int year) {
    return '© $year Forma. جميع الحقوق محفوظة.';
  }

  @override
  String get wrongCredentials => 'اسم المستخدم أو كلمة المرور غير صحيحة';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabWelcome => 'مرحبًا';

  @override
  String get tabPackages => 'الباقات';

  @override
  String get tabCheckIns => 'الزيارات';

  @override
  String get tabAccount => 'الحساب';

  @override
  String greeting(String name) {
    return 'أهلًا، $name';
  }

  @override
  String get membershipOnHold =>
      'عضويتك موقوفة مؤقتًا. يرجى التحدث مع الاستقبال.';

  @override
  String suspendedUntil(String date) {
    return 'موقوفة حتى $date.';
  }

  @override
  String frozenUntil(String date) {
    return 'العضوية مجمّدة حتى $date.';
  }

  @override
  String get frozen => 'العضوية مجمّدة.';

  @override
  String get showAtReception => 'اعرض هذا في الاستقبال';

  @override
  String get noMemberIdYet => 'لا يوجد رقم عضوية بعد';

  @override
  String memberNumber(String code) {
    return 'عضو رقم $code';
  }

  @override
  String get noActivePackage =>
      'لا توجد باقة نشطة. اسأل الاستقبال عن الاشتراكات.';

  @override
  String sessionsLeftOf(int left, int total) {
    return 'متبقٍ $left من $total حصة';
  }

  @override
  String startsOn(String date) {
    return 'تبدأ في $date';
  }

  @override
  String endsOnDaysLeft(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متبقٍ $days يومًا',
      few: 'متبقٍ $days أيام',
      two: 'متبقٍ يومان',
      one: 'متبقٍ يوم واحد',
      zero: 'اليوم الأخير',
    );
    return 'تنتهي في $date · $_temp0';
  }

  @override
  String get personalTraining => 'التدريب الشخصي';

  @override
  String expiresOn(String date) {
    return 'تنتهي في $date';
  }

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String guestWelcomeTitle(String gym) {
    return 'أهلًا بك في $gym';
  }

  @override
  String get guestBadge => 'حساب ضيف';

  @override
  String get guestWelcomeBody =>
      'أنت مسجّل في الجيم كضيف. زُر الاستقبال لاختيار باقة والاشتراك كعضو.';

  @override
  String get messageGymWhatsapp => 'راسل الجيم على واتساب';

  @override
  String get noPackages => 'لا توجد باقات بعد.';

  @override
  String get start => 'البداية';

  @override
  String get end => 'النهاية';

  @override
  String get sessions => 'الحصص';

  @override
  String sessionsUsedLeft(int used, int left) {
    return 'مستخدم $used · متبقٍ $left';
  }

  @override
  String get sessionCredits => 'رصيد الحصص';

  @override
  String countOfTotal(int count, int total) {
    return '$count من $total';
  }

  @override
  String get freezeAllowance => 'رصيد التجميد';

  @override
  String daysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يومًا',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get invitations => 'الدعوات';

  @override
  String get noCheckIns => 'لا توجد زيارات بعد.';

  @override
  String get checkInSession => 'حصة';

  @override
  String get checkInGym => 'زيارة الجيم';

  @override
  String get memberIdLabel => 'رقم العضوية';

  @override
  String get guestIdLabel => 'رقم النظام';

  @override
  String get phone => 'الهاتف';

  @override
  String get birthdate => 'تاريخ الميلاد';

  @override
  String get branch => 'الفرع';

  @override
  String get coach => 'المدرب';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get poweredBy => 'مدعوم من Forma';

  @override
  String get signOutQuestion => 'تسجيل الخروج؟';

  @override
  String get signOutBody =>
      'ستحتاج إلى اسم المستخدم وكلمة المرور لتسجيل الدخول مرة أخرى.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get language => 'اللغة';

  @override
  String get languagePhone => 'لغة الهاتف';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get appearance => 'المظهر';

  @override
  String get appearancePhone => 'مثل الهاتف';

  @override
  String get appearanceLight => 'فاتح';

  @override
  String get appearanceDark => 'داكن';

  @override
  String get useAtLeast8 => 'استخدم 8 أحرف على الأقل';

  @override
  String get useLetterAndNumber => 'استخدم حرفًا ورقمًا واحدًا على الأقل';

  @override
  String get differentPassword => 'اختر كلمة مرور مختلفة عن الحالية';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور';

  @override
  String get welcomeChoosePassword =>
      'أهلًا بك! اختر كلمة مرور خاصة بك بدلًا من التي أرسلها لك الجيم.';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get currentPasswordRequired => 'كلمة المرور الحالية مطلوبة';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get newPasswordHelper => '8 أحرف أو أكثر، تشمل حرفًا ورقمًا';

  @override
  String get confirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get savePassword => 'حفظ كلمة المرور';

  @override
  String get statusActive => 'نشطة';

  @override
  String get statusUpcoming => 'قادمة';

  @override
  String get statusExpired => 'منتهية';

  @override
  String get statusCompleted => 'مكتملة';

  @override
  String get statusUsedUp => 'مستهلكة';

  @override
  String get statusClosed => 'مغلقة';

  @override
  String get statusCancelled => 'ملغاة';

  @override
  String get statusRefunded => 'مستردة';

  @override
  String get statusTransferred => 'منقولة';

  @override
  String get tabShop => 'المتجر';

  @override
  String get tabSchedule => 'الجدول';

  @override
  String get tabActivity => 'نشاطي';

  @override
  String get visitReception => 'للاشتراك أو الحجز، تفضّل بزيارة الاستقبال.';

  @override
  String priceEgp(String amount) {
    return '$amount EGP';
  }

  @override
  String durationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شهرًا',
      few: '$count أشهر',
      two: 'شهران',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String gymVisits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زيارة للجيم',
      one: 'زيارة واحدة للجيم',
    );
    return '$_temp0';
  }

  @override
  String get unlimitedGym => 'دخول غير محدود للجيم';

  @override
  String get allClasses => 'كل الحصص';

  @override
  String classesList(String names) {
    return 'الحصص: $names';
  }

  @override
  String classCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رصيد حصص',
      one: 'رصيد حصة واحدة',
    );
    return '$_temp0';
  }

  @override
  String freePtSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جلسات تدريب شخصي مجانية',
      one: 'جلسة تدريب شخصي مجانية',
    );
    return '$_temp0';
  }

  @override
  String freezeUpTo(int count) {
    return 'تجميد حتى $count يوم';
  }

  @override
  String guestInvitations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعوات للضيوف',
      one: 'دعوة ضيف واحدة',
    );
    return '$_temp0';
  }

  @override
  String sharedBy(int count) {
    return 'مشترك بين $count أشخاص';
  }

  @override
  String giftFreezeDays(int count) {
    return 'هدية: $count أيام تجميد إضافية';
  }

  @override
  String giftInvitations(int count) {
    return 'هدية: $count دعوات إضافية';
  }

  @override
  String giftPtSessions(int count) {
    return 'هدية: $count جلسات تدريب شخصي';
  }

  @override
  String giftClassCredits(int count) {
    return 'هدية: $count رصيد حصص';
  }

  @override
  String giftItem(String name) {
    return 'هدية: $name';
  }

  @override
  String branchesList(String names) {
    return 'الفروع: $names';
  }

  @override
  String get dropInsTitle => 'الزيارات الفردية';

  @override
  String get dropInsHint => 'ادفع لزيارة واحدة بدون اشتراك.';

  @override
  String get gymDayPass => 'تذكرة يوم للجيم';

  @override
  String gymDayPassBranch(String branch) {
    return 'تذكرة يوم للجيم · $branch';
  }

  @override
  String get catalogLoadFailed =>
      'تعذّر تحميل عروض الجيم. اسحب للأسفل لإعادة المحاولة.';

  @override
  String get noPackagesYet => 'لا توجد باقات لعرضها بعد.';

  @override
  String get youreIn => 'أنت مسجّل';

  @override
  String seatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متبقي $count مكانًا',
      few: 'متبقي $count أماكن',
      two: 'متبقي مكانان',
      one: 'متبقي مكان واحد',
    );
    return '$_temp0';
  }

  @override
  String get classFull => 'مكتمل';

  @override
  String get joinWaitlist => 'انضم لقائمة الانتظار';

  @override
  String get leaveWaitlist => 'اترك قائمة الانتظار';

  @override
  String waitlistPosition(int position) {
    return 'رقم $position في قائمة الانتظار';
  }

  @override
  String waitlistWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصًا في الانتظار',
      few: '$count أشخاص في الانتظار',
      two: 'شخصان في الانتظار',
      one: 'شخص واحد في الانتظار',
    );
    return '$_temp0';
  }

  @override
  String get claimSpot => 'احجز المكان';

  @override
  String spotHeldFor(String time) {
    return 'محجوز لك · $time';
  }

  @override
  String get waitlistJoinTitle => 'تنضم لقائمة الانتظار؟';

  @override
  String get waitlistJoinBody =>
      'لو فرغ مكان، نحجزه لك لوقت قصير ونرسل لك إشعارًا. احجزه من التطبيق قبل انتهاء الحجز. قائمة الانتظار تُغلق قبل الحصة بساعة.';

  @override
  String get waitlistJoined => 'أنت في قائمة الانتظار';

  @override
  String get waitlistLeft => 'خرجت من قائمة الانتظار';

  @override
  String get waitlistLeaveConfirm => 'تترك قائمة الانتظار؟';

  @override
  String get waitlistLeaveHeldBody =>
      'المكان المحجوز لك سيذهب للشخص التالي في الانتظار.';

  @override
  String get spotClaimed => 'تم حجز المكان. أنت مسجل في الحصة.';

  @override
  String dropInPrice(String amount) {
    return 'زيارة واحدة $amount EGP';
  }

  @override
  String get scheduleLoadFailed =>
      'تعذّر تحميل جدول الحصص. اسحب للأسفل لإعادة المحاولة.';

  @override
  String noClassesNextDays(int count) {
    return 'لا توجد حصص خلال الـ $count أيام القادمة.';
  }

  @override
  String get allBranches => 'كل الفروع';

  @override
  String get bookClass => 'احجز';

  @override
  String get bookDropIn => 'احجز · ادفع في الجيم';

  @override
  String get bookingConfirmTitle => 'حجز هذه الحصة؟';

  @override
  String bookingDropInBody(String amount) {
    return 'هذه الحصة غير مشمولة في باقتك. ادفع $amount جنيه في الاستقبال عند وصولك.';
  }

  @override
  String get bookingDropInBodyNoPrice =>
      'هذه الحصة غير مشمولة في باقتك. ادفع في الاستقبال عند وصولك.';

  @override
  String get confirmBooking => 'احجز الآن';

  @override
  String get bookingDone => 'تم الحجز. نراك هناك!';

  @override
  String get cancelBooking => 'إلغاء الحجز';

  @override
  String get cancelBookingConfirm => 'إلغاء مكانك في هذه الحصة؟';

  @override
  String get bookingCancelled => 'تم إلغاء الحجز.';

  @override
  String cancelUntil(int hours) {
    return 'يمكنك الإلغاء حتى $hours ساعة قبل الحصة.';
  }

  @override
  String get keepIt => 'الإبقاء عليه';

  @override
  String get bookedLabel => 'محجوز';

  @override
  String get bookedPayAtGym => 'محجوز · ادفع في الجيم';

  @override
  String get inYourPackage => 'ضمن باقتك';

  @override
  String get orderPayAtGym => 'اطلب وادفع في الجيم';

  @override
  String get payAtGymHint => 'اطلب من هنا، ثم ادفع في الاستقبال.';

  @override
  String orderConfirmTitle(String name) {
    return 'طلب $name؟';
  }

  @override
  String orderConfirmBody(String amount, int hours) {
    return 'سيجهّزه الاستقبال لك. ادفع $amount جنيه في الجيم خلال $hours ساعة.';
  }

  @override
  String orderConfirmBodyNoPrice(int hours) {
    return 'سيجهّزه الاستقبال لك. ادفع في الجيم خلال $hours ساعة.';
  }

  @override
  String get placeOrder => 'تأكيد الطلب';

  @override
  String get orderPlacedTitle => 'تم الطلب';

  @override
  String get orderPlacedBody => 'اعرض هذا الرقم في الاستقبال للدفع:';

  @override
  String get done => 'تم';

  @override
  String get tabBookings => 'الحجوزات';

  @override
  String get tabOrders => 'الطلبات';

  @override
  String get tabRequests => 'الطلبات الخاصة';

  @override
  String get upcomingLabel => 'القادمة';

  @override
  String get pastLabel => 'السابقة';

  @override
  String get noBookings => 'لا توجد حجوزات بعد. احجز حصة من الجدول.';

  @override
  String get noOrders => 'لا توجد طلبات بعد.';

  @override
  String get loadFailed => 'تعذّر التحميل. اسحب للمحاولة مرة أخرى.';

  @override
  String get errNoConnection =>
      'تعذّر الوصول إلى الخادم. تحقّق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get bookingAttended => 'حضرت';

  @override
  String get bookingCancelledStatus => 'ملغي';

  @override
  String get bookingMissed => 'لم تحضر';

  @override
  String get orderStatusPending => 'ادفع في الاستقبال';

  @override
  String get orderStatusDone => 'تم';

  @override
  String get orderStatusExpired => 'انتهت المهلة';

  @override
  String get orderStatusCancelled => 'ملغي';

  @override
  String orderHeldUntil(String when) {
    return 'محجوز حتى $when';
  }

  @override
  String orderNumber(String number) {
    return 'طلب $number';
  }

  @override
  String classDropIn(String name) {
    return 'حصة بالزيارة · $name';
  }

  @override
  String get cancelOrder => 'إلغاء الطلب';

  @override
  String get cancelOrderConfirm => 'إلغاء هذا الطلب؟';

  @override
  String get orderCancelled => 'تم إلغاء الطلب.';

  @override
  String get askFreeze => 'اطلب تجميد';

  @override
  String get askPt => 'اطلب حصة تدريب خاص';

  @override
  String freezeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم تجميد متبقٍ',
      many: '$count يوم تجميد متبقٍ',
      few: '$count أيام تجميد متبقية',
      two: 'يوما تجميد متبقيان',
      one: 'يوم تجميد واحد متبقٍ',
      zero: 'لا توجد أيام تجميد متبقية',
    );
    return '$_temp0';
  }

  @override
  String get needPackageToFreeze => 'تحتاج إلى باقة نشطة لطلب التجميد.';

  @override
  String get freezeStartLabel => 'تاريخ البدء';

  @override
  String get freezeDaysLabel => 'الأيام';

  @override
  String get noteOptional => 'ملاحظة (اختياري)';

  @override
  String get sendRequest => 'إرسال الطلب';

  @override
  String get ptPreferredTime => 'ما الموعد المناسب لك؟';

  @override
  String get ptPreferredHint => 'مثال: مساء أيام الأسبوع';

  @override
  String get ptDetailsRequired => 'أخبر الجيم بالموعد المناسب لك.';

  @override
  String get requestSent => 'تم إرسال الطلب. سيرد الجيم هنا.';

  @override
  String requestFreezeTitle(int days, String date) {
    return 'تجميد $days يوم من $date';
  }

  @override
  String get requestPtTitle => 'حصة تدريب خاص';

  @override
  String get requestPending => 'بالانتظار';

  @override
  String get requestApproved => 'تمت الموافقة';

  @override
  String get requestDeclined => 'مرفوض';

  @override
  String get requestCancelled => 'ملغي';

  @override
  String gymReply(String note) {
    return 'الجيم: $note';
  }

  @override
  String get cancelRequest => 'إلغاء الطلب';

  @override
  String get noRequests => 'لا توجد طلبات بعد.';

  @override
  String get requestWaiting => 'لديك طلب مماثل بالانتظار بالفعل.';

  @override
  String get errSlotFull => 'هذه الحصة ممتلئة.';

  @override
  String get errAlreadyBooked => 'أنت مسجّل في هذه الحصة بالفعل.';

  @override
  String errBookingLimit(int count) {
    return 'يمكنك الاحتفاظ بـ $count حجوزات قادمة كحد أقصى.';
  }

  @override
  String get errNotCovered => 'باقتك لا تشمل هذه الحصة. يرجى سؤال الاستقبال.';

  @override
  String get errTooLateToCancel =>
      'فات وقت الإلغاء من التطبيق. يرجى التواصل مع الجيم.';

  @override
  String get errSlotStarted => 'بدأت هذه الحصة بالفعل.';

  @override
  String errOutsideWindow(int count) {
    return 'يمكنك الحجز حتى $count أيام مقدمًا.';
  }

  @override
  String get errOrderOpen =>
      'لديك طلب باقة قيد التنفيذ بالفعل. أكمله أو ألغِه أولًا.';

  @override
  String get errPackageGone => 'هذه الباقة لم تعد متاحة.';

  @override
  String get errFreezeLimit => 'لا توجد لديك أيام تجميد كافية.';

  @override
  String get errAccountOnHold => 'حسابك موقوف مؤقتًا. يرجى سؤال الاستقبال.';

  @override
  String get errNotAvailable => 'هذا غير متاح في الجيم الخاص بك حاليًا.';

  @override
  String get payByInstapay => 'الدفع عبر إنستاباي';

  @override
  String get buyWithInstapay => 'اشترِ عبر إنستاباي';

  @override
  String get buyPackage => 'شراء';

  @override
  String get payInstapayHint => 'اشترِ من هنا وادفع عبر إنستاباي.';

  @override
  String get payBothHint =>
      'اشترِ من هنا، ثم ادفع في الاستقبال أو عبر إنستاباي.';

  @override
  String get choosePaymentTitle => 'كيف تريد الدفع؟';

  @override
  String get payAtGymOption => 'الدفع في الجيم';

  @override
  String payAtGymOptionHint(int hours) {
    return 'يحجزها الاستقبال لمدة $hours ساعة.';
  }

  @override
  String get payInstapayOptionHint => 'حوّل الآن وأرسل لقطة الشاشة هنا.';

  @override
  String instapayConfirmBody(String amount, int hours) {
    return 'ستحوّل $amount جنيه عبر إنستاباي، ثم ترسل لقطة الشاشة خلال $hours ساعة.';
  }

  @override
  String get continueLabel => 'متابعة';

  @override
  String get instapayAmount => 'المبلغ المطلوب تحويله';

  @override
  String get instapayReference => 'المرجع';

  @override
  String get instapayReferenceHint =>
      'اكتبه في ملاحظة التحويل ليتعرّف الجيم على دفعتك.';

  @override
  String get instapaySendTo => 'أرسل إلى';

  @override
  String get instapayAddress => 'عنوان إنستاباي';

  @override
  String get instapayMobile => 'رقم الموبايل';

  @override
  String get instapayAccountName => 'اسم الحساب';

  @override
  String get openInstapay => 'افتح إنستاباي';

  @override
  String get copyLabel => 'نسخ';

  @override
  String get copiedLabel => 'تم النسخ';

  @override
  String get instapaySteps =>
      'حوّل المبلغ بالضبط، والتقط صورة لشاشة التأكيد، ثم أرسلها هنا.';

  @override
  String get sendScreenshot => 'إرسال لقطة الشاشة';

  @override
  String get sendNewScreenshot => 'إرسال لقطة شاشة جديدة';

  @override
  String get sendingScreenshot => 'جارٍ الإرسال…';

  @override
  String proofDueBy(String when) {
    return 'أرسل لقطة الشاشة قبل $when';
  }

  @override
  String proofRejected(String reason) {
    return 'لم يتمكن الجيم من قبول لقطة الشاشة: $reason';
  }

  @override
  String get proofSent => 'تم إرسال لقطة الشاشة. يراجع الجيم دفعتك الآن.';

  @override
  String get paymentConfirmed => 'تم تأكيد الدفع. يضيف الاستقبال باقتك الآن.';

  @override
  String get orderClosedNote => 'هذا الطلب مغلق.';

  @override
  String get orderStatusSendProof => 'أرسل لقطة الشاشة';

  @override
  String get orderStatusChecking => 'قيد المراجعة';

  @override
  String get orderStatusPaid => 'مدفوع';

  @override
  String get viewPayment => 'تفاصيل الدفع';

  @override
  String get errProofLimit => 'يرجى التواصل مع الجيم بخصوص هذه الدفعة.';

  @override
  String get errProofClosed => 'لم يعد هذا الطلب يقبل لقطات شاشة.';

  @override
  String get errImageUnreadable => 'تعذر فتح الصورة. جرّب لقطة شاشة أخرى.';

  @override
  String get errPhotoAccess =>
      'تعذّر فتح الكاميرا أو الصور. اسمح بالوصول من الإعدادات وحاول مرة أخرى.';

  @override
  String uploadTooBig(int mb) {
    return 'الملف ده أكبر من $mb ميجا. اختار ملف أصغر.';
  }

  @override
  String get uploadHintPhoto => 'JPG أو PNG، لحد 15 ميجا';

  @override
  String get uploadHintDocument => 'صورة أو PDF (لحد 40 صفحة)، لحد 15 ميجا';

  @override
  String get payByCard => 'الدفع بالبطاقة';

  @override
  String get payByCardOption => 'ادفع بالبطاقة الآن';

  @override
  String get payByCardOptionHint =>
      'عبر صفحة الدفع الآمنة الخاصة بالجيم، خلال دقيقة.';

  @override
  String get payManyHint => 'اشترِ من هنا: ادفع بالبطاقة أو اختر طريقة أخرى.';

  @override
  String get payCardHint => 'اشترِ من هنا وادفع بالبطاقة.';

  @override
  String get buyWithCard => 'اشترِ بالبطاقة';

  @override
  String get cardChecking => 'جارٍ التحقق من الدفع…';

  @override
  String cardDeclined(String reason) {
    return 'لم تتم عملية الدفع: $reason';
  }

  @override
  String get cardPackageHint => 'تُضاف باقتك فور إتمام الدفع.';

  @override
  String get cardClassHint => 'يتأكد مكانك فور إتمام الدفع.';

  @override
  String cardHeldUntil(String when) {
    return 'ادفع قبل $when للاحتفاظ بهذا الطلب.';
  }

  @override
  String payAmountByCard(String amount) {
    return 'ادفع $amount جنيه بالبطاقة';
  }

  @override
  String get orderNotPayable => 'لم يعد من الممكن دفع هذا الطلب من هنا.';

  @override
  String get cardSecureNote =>
      'تذهب بيانات بطاقتك إلى مزوّد الدفع الخاص بالجيم، ولا تصل إلى هذا التطبيق أبدًا.';

  @override
  String get cardPaidTitle => 'تم استلام الدفع';

  @override
  String get cardPaidNeedsGym =>
      'تم استلام الدفع. سيكمل الجيم إضافة باقتك. لا داعي للدفع مرة أخرى.';

  @override
  String get cardPaidPackage => 'تمت إضافة باقتك.';

  @override
  String get cardPaidClass => 'تم حجز مكانك في الحصة.';

  @override
  String get cardPaidFinishing => 'يكمل الجيم طلبك الآن.';

  @override
  String get cardFailedTitle => 'لم يكتمل الدفع';

  @override
  String get cardPendingTitle => 'ما زلنا ننتظر رد البنك';

  @override
  String get cardPendingBody =>
      'إذا دفعت، سيتحدّث طلبك خلال دقيقة. راجع طلباتي.';

  @override
  String get cardClosedTitle => 'الطلب مغلق';

  @override
  String cardEnding(String last4) {
    return 'بطاقة تنتهي بـ $last4';
  }

  @override
  String get bookingPayByCard => 'ادفع للتأكيد';

  @override
  String get bookedPaid => 'محجوز · مدفوع';

  @override
  String get paidClassCancelHint => 'تم الدفع. للإلغاء تواصل مع الجيم.';

  @override
  String get payNow => 'ادفع الآن';

  @override
  String get orderStatusPayByCard => 'في انتظار الدفع بالبطاقة';

  @override
  String get orderStatusPaidCard => 'مدفوع';

  @override
  String get orderStatusRefunded => 'تم الاسترداد';

  @override
  String bookingDropInCardBody(String amount) {
    return 'هذه الحصة ليست ضمن باقتك. ادفع $amount جنيه بالبطاقة الآن لحجز مكانك.';
  }

  @override
  String get continueToPayment => 'المتابعة إلى الدفع';

  @override
  String get errAlreadyCheckedIn => 'تم تسجيل حضورك في هذه الحصة بالفعل.';

  @override
  String get errPaidBooking =>
      'لقد دفعت ثمن هذه الحصة. تواصل مع الجيم لإلغائها.';

  @override
  String get errPaymentPage => 'تعذّر فتح صفحة الدفع. حاول مرة أخرى بعد قليل.';

  @override
  String get statSessionsLeft => 'حصص متبقية';

  @override
  String get statDaysLeft => 'أيام متبقية';

  @override
  String endsOn(String date) {
    return 'تنتهي في $date';
  }

  @override
  String get nextClass => 'الحصة القادمة';

  @override
  String minutesShort(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get qrFullScreen => 'عرض رمز QR بملء الشاشة';

  @override
  String get homeLoadFailed => 'تعذّر تحميل عضويتك.';

  @override
  String get currencyEgp => 'EGP';

  @override
  String get packageOverline => 'باقة';

  @override
  String get whatsIncluded => 'ماذا تشمل';

  @override
  String get howToPay => 'طريقة الدفع';

  @override
  String get giftLabel => 'هدية';

  @override
  String get packageDetails => 'التفاصيل';

  @override
  String moreCount(int count) {
    return '+$count أخرى';
  }

  @override
  String get noClassesThisDay => 'لا توجد حصص في هذا اليوم.';

  @override
  String get stepPlaced => 'تم الطلب';

  @override
  String get stepPay => 'الدفع';

  @override
  String get stepGymChecks => 'مراجعة الجيم';

  @override
  String get uploadScreenshotHint => 'اختر إيصال التحويل من صورك.';

  @override
  String get accountProfile => 'بياناتك';

  @override
  String get accountSettings => 'الإعدادات';

  @override
  String get guestWelcomeBodyShop =>
      'أنت مسجّل لدى الجيم كضيف. اختر باقة لتصبح عضوًا.';

  @override
  String get guestBrowsePackages => 'تصفّح الباقات';

  @override
  String get guestOtherWays => 'طرق أخرى للاشتراك';

  @override
  String get guestVisitReception => 'زُر الاستقبال';

  @override
  String get guestVisitReceptionHint => 'سيساعدك الفريق في اختيار الباقة.';

  @override
  String get guestSeeSchedule => 'اطّلع على جدول الحصص';

  @override
  String get guestHowToJoin => 'كيف تشترك';

  @override
  String get shopCategoriesTitle => 'تصفّح حسب الفئة';

  @override
  String get shopAllPackages => 'كل الباقات';

  @override
  String get shopOtherCategory => 'باقات أخرى';

  @override
  String shopPackagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count باقة',
      few: '$count باقات',
      two: 'باقتان',
      one: 'باقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get shopFrom => 'تبدأ من';

  @override
  String get shopSearchHint => 'ابحث في الباقات';

  @override
  String get shopNoMatches => 'لا توجد باقات تطابق بحثك.';

  @override
  String get shopLoadMoreFailed => 'تعذّر تحميل المزيد من الباقات.';

  @override
  String shopShowingCount(int shown, int total) {
    return 'عرض $shown من $total';
  }

  @override
  String get coachingTab => 'التدريب';

  @override
  String get coachingToday => 'النهارده';

  @override
  String get coachingMyPlan => 'خطتي';

  @override
  String get myProgress => 'InBody';

  @override
  String get coachingWorkout => 'التمرين';

  @override
  String get coachingMeals => 'الوجبات';

  @override
  String get coachingRestDay => 'يوم راحة';

  @override
  String get coachingRestDayHint =>
      'مفيش تمرين متحدد لليوم ده. ارتاح، أو اختار يوم تتمرّن فيه.';

  @override
  String get coachingPickDay => 'اتمرّن برضه';

  @override
  String get coachingNoPlan => 'الكوتش لسه ماشاركش معاك خطة.';

  @override
  String get coachingPlanHidden => 'الكوتش موقّف الخطة دي دلوقتي.';

  @override
  String get coachingPtExpired =>
      'فترة التدريب الشخصي خلصت، فالخطة اتوقفت. جدّد عند الاستقبال عشان تكمّل.';

  @override
  String get coachingSetsDone => 'مجموعات خلصت';

  @override
  String get coachingMealsDone => 'وجبات خلصت';

  @override
  String coachingSetLabel(int n) {
    return 'مجموعة $n';
  }

  @override
  String get coachingWarmup => 'إحماء';

  @override
  String get coachingReps => 'عدّات';

  @override
  String get coachingKg => 'كجم';

  @override
  String coachingRestSeconds(int seconds) {
    return 'راحة $seconds ث';
  }

  @override
  String coachingTempo(String tempo) {
    return 'الإيقاع $tempo';
  }

  @override
  String get coachingRestTimer => 'راحة';

  @override
  String get coachingSkip => 'تخطّي';

  @override
  String get coachingWorkoutDone => 'التمرين خلص. عاش!';

  @override
  String coachingMarkSet(int n) {
    return 'المجموعة $n خلصت';
  }

  @override
  String get coachingKcal => 'سعرة';

  @override
  String get coachingProtein => 'بروتين';

  @override
  String get coachingCarbs => 'كربوهيدرات';

  @override
  String get coachingFat => 'دهون';

  @override
  String get coachingAteMeal => 'أكلت الوجبة دي';

  @override
  String coachingOr(String name) {
    return 'أو $name';
  }

  @override
  String get coachingSavedOffline =>
      'اتحفظ على موبايلك، وهيتبعت أول ما النت يرجع.';

  @override
  String get coachingOfflineData => 'إنت أوفلاين. ده اللي متسجّل على موبايلك.';

  @override
  String get coachingPlanUpdated => 'الكوتش حدّث خطتك. بنحمّل الجديدة.';

  @override
  String get coachingTooOld => 'تقدر تعدّل العلامات لآخر 7 أيام بس.';

  @override
  String get coachingWorkoutPlan => 'خطة التمرين';

  @override
  String get coachingMealPlan => 'خطة الأكل';

  @override
  String get coachingDailyTargets => 'الأهداف اليومية';

  @override
  String get coachingAnyDay => 'أي يوم';

  @override
  String get coachingPreviousDay => 'اليوم اللي فات';

  @override
  String get coachingNextDay => 'اليوم اللي جاي';

  @override
  String get coachingBackToToday => 'ارجع للنهارده';

  @override
  String get coachingStreak => 'أيام ورا بعض';

  @override
  String get coachingActiveDays => 'أيام نشاط';

  @override
  String get coachingLast30Days => 'آخر 30 يوم';

  @override
  String get coachingMeasurements => 'القياسات';

  @override
  String get coachingAddMeasurement => 'ضيف قياس';

  @override
  String get coachingNoMeasurements =>
      'مفيش قياسات لسه. ضيف وزنك أو نتيجة InBody.';

  @override
  String get coachingWeight => 'الوزن';

  @override
  String get coachingBodyFat => 'نسبة الدهون';

  @override
  String get coachingMuscle => 'العضل';

  @override
  String get coachingWeightKgLabel => 'الوزن (كجم)';

  @override
  String get coachingMuscleKgLabel => 'الكتلة العضلية (كجم)';

  @override
  String get coachingFatMassKgLabel => 'كتلة الدهون (كجم)';

  @override
  String get coachingBodyFatPctLabel => 'نسبة الدهون (%)';

  @override
  String get coachingBmiLabel => 'مؤشر كتلة الجسم';

  @override
  String get coachingVisceralLabel => 'مستوى الدهون الحشوية';

  @override
  String get coachingBmrLabel => 'معدل الحرق الأساسي (سعرة)';

  @override
  String get coachingWaterLabel => 'مياه الجسم (لتر)';

  @override
  String get coachingInbodyScoreLabel => 'درجة InBody';

  @override
  String get coachingNotesLabel => 'ملاحظات';

  @override
  String get coachingMeasuredOn => 'التاريخ';

  @override
  String get coachingMoreFields => 'نتايج InBody تانية';

  @override
  String get coachingWeightRequired => 'اكتب وزنك';

  @override
  String coachingNumberRange(String min, String max) {
    return 'اكتب رقم من $min لـ $max';
  }

  @override
  String get coachingSave => 'حفظ';

  @override
  String get coachingMeasurementSaved => 'اتحفظ. الكوتش يقدر يشوفه دلوقتي.';

  @override
  String get coachingDelete => 'مسح';

  @override
  String get coachingDeleteTitle => 'تمسح القياس ده؟';

  @override
  String get coachingDeleteBody =>
      'القياسات اللي ضفتها تقدر تمسحها خلال 24 ساعة.';

  @override
  String get coachingDeleted => 'القياس اتمسح';

  @override
  String get coachingAddedByGym => 'اتضاف من الجيم';

  @override
  String coachingCoachComment(String comment) {
    return 'الكوتش: $comment';
  }

  @override
  String get coachingSinceStart => 'من أول قياس';

  @override
  String get coachingWeightTrend => 'تطوّر الوزن';

  @override
  String get coachingHomeCardTitle => 'خطة النهارده';

  @override
  String get coachingHomeCardBody => 'تمرينك ووجباتك من الكوتش.';

  @override
  String get coachingOpenPlan => 'افتح خطتي';

  @override
  String coachingExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تمرين',
      few: '$count تمارين',
      two: 'تمرينين',
      one: 'تمرين واحد',
      zero: 'مفيش تمارين',
    );
    return '$_temp0';
  }

  @override
  String get coachingScanTitle => 'امسح ورقة InBody';

  @override
  String get coachingScanBody =>
      'صوّر الورقة أو اختر ملف PDF. نملأ الأرقام، ثم تراجعها أنت.';

  @override
  String get coachingScanCamera => 'التقط صورة';

  @override
  String get coachingScanGallery => 'اختر صورة';

  @override
  String get coachingScanPdf => 'اختر PDF';

  @override
  String get coachingScanAgain => 'امسح مرة أخرى';

  @override
  String get coachingScanning => 'نقرأ الورقة…';

  @override
  String get coachingScanReview =>
      'راجع كل رقم مع الورقة قبل الحفظ. القراءة قد تخطئ.';

  @override
  String get coachingScanReadField => 'مقروء من الورقة. راجعه.';

  @override
  String get coachingScanDroppedField => 'لم نقرأ هذا بوضوح. اكتبه من الورقة.';

  @override
  String get coachingScanConfirm => 'راجعت هذه الأرقام مع الورقة';

  @override
  String get coachingScanConfirmRequired => 'ضع علامة بعد مراجعة الأرقام.';

  @override
  String get coachingScanAttachFailed =>
      'تم الحفظ، لكن لم نتمكن من إرفاق الورقة.';

  @override
  String get coachingScanPrintout => 'ورقتك';

  @override
  String get coachingProteinLabel => 'البروتين (كجم)';

  @override
  String get coachingMineralLabel => 'المعادن (كجم)';

  @override
  String get coachingScanUnsureField => 'راجع هذا جيدًا: كانت قراءته صعبة.';

  @override
  String get privacyAndData => 'الخصوصية والبيانات';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountIntro =>
      'سيتم حذف حسابك في التطبيق وتسجيل خروجك من كل الهواتف.';

  @override
  String get deleteAccountRemoves =>
      'يُحذف الآن: اسم الدخول وكلمة المرور، والهواتف المسجّلة لاستقبال الإشعارات، وبيانات الصحة القادمة من ساعتك.';

  @override
  String get deleteAccountGymKeeps =>
      'يحتفظ الجيم بسجلاته الخاصة بعضويتك واشتراكاتك ومدفوعاتك وحضورك. لمسحها، تواصل مع الجيم.';

  @override
  String get deleteAccountComeBack =>
      'لاستخدام التطبيق مرة أخرى لاحقًا، اطلب من الجيم بيانات دخول جديدة.';

  @override
  String get deleteAccountPasswordHelper => 'أدخل كلمة المرور لتأكيد هويتك.';

  @override
  String get deleteAccountQuestion => 'حذف حسابك؟';

  @override
  String get deleteAccountConfirmBody =>
      'سيتم تسجيل خروجك ولن تتمكن من الدخول بنفس اسم المستخدم وكلمة المرور مرة أخرى. لا يمكن التراجع عن ذلك.';

  @override
  String get accountDeletedNotice => 'تم حذف حسابك.';

  @override
  String get cardChoiceTitle => 'بتسجل دخول لإيه؟';

  @override
  String get cardChoiceBody => 'استخدمت كارتك. اختار واحد.';

  @override
  String cardChoiceBodyAt(String branch) {
    return 'استخدمت كارتك في $branch. اختار واحد.';
  }

  @override
  String get cardChoiceClass => 'حصة محجوزة';

  @override
  String get cardChoicePt => 'جلسة تدريب شخصي';

  @override
  String get cardChoiceOpenGym => 'جيم مفتوح';

  @override
  String get cardChoiceDone => 'تم تسجيل دخولك.';

  @override
  String get cardChoiceExpired => 'الوقت خلص. اطلب من الاستقبال يسجل دخولك.';

  @override
  String get cardChoiceLater => 'مش دلوقتي';

  @override
  String get gymBusynessTitle => 'زحام الجيم الآن';

  @override
  String get peakHoursTitle => 'أوقات الذروة';

  @override
  String get busyQuiet => 'هادئ';

  @override
  String get busyModerate => 'متوسط';

  @override
  String get busyBusy => 'مزدحم';

  @override
  String get busyPacked => 'مزدحم جدًا';

  @override
  String capacityNow(int percent) {
    return 'السعة الآن $percent%';
  }

  @override
  String get busyNowHint => 'الآن، حسب تسجيلات الدخول';

  @override
  String busyNowWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو موجود الآن',
      many: '$count عضوًا موجودون الآن',
      few: '$count أعضاء موجودون الآن',
      two: 'عضوان موجودان الآن',
      one: 'عضو واحد موجود الآن',
      zero: 'لا يوجد أعضاء الآن',
    );
    return '$_temp0';
  }

  @override
  String peakUntil(String time) {
    return 'وقت الذروة حتى $time';
  }

  @override
  String peakToday(String start, String end) {
    return 'الذروة اليوم $start – $end';
  }

  @override
  String get peakOverToday => 'انتهت أوقات الذروة اليوم';

  @override
  String get noPeakToday => 'لا توجد أوقات ذروة اليوم';

  @override
  String get chooseBranch => 'اختر الفرع';

  @override
  String get homeOfflineSaved =>
      'أنت غير متصل. نعرض آخر بيانات محفوظة — رمز QR يعمل في الاستقبال.';

  @override
  String get homeRefreshFailedSaved =>
      'تعذّر تحديث عضويتك. نعرض آخر بيانات محفوظة.';

  @override
  String get coachingMachine => 'الجهاز';

  @override
  String get coachingHowTo => 'طريقة الأداء';

  @override
  String get coachingTips => 'نصائح';

  @override
  String get coachingWatchDemo => 'شاهد الشرح';

  @override
  String get coachingNoSteps => 'لا توجد خطوات لهذا التمرين بعد. اسأل مدربك.';

  @override
  String coachingMuscleName(String muscle) {
    String _temp0 = intl.Intl.selectLogic(muscle, {
      'chest': 'صدر',
      'upper_back': 'ظهر علوي',
      'lats': 'مجانص',
      'lower_back': 'ظهر سفلي',
      'traps': 'ترابيس',
      'front_delts': 'كتف أمامي',
      'side_delts': 'كتف جانبي',
      'rear_delts': 'كتف خلفي',
      'biceps': 'بايسبس',
      'triceps': 'ترايسبس',
      'forearms': 'سواعد',
      'abs': 'بطن',
      'obliques': 'جوانب البطن',
      'glutes': 'أرداف',
      'quads': 'أمامي الفخذ',
      'hamstrings': 'خلفي الفخذ',
      'adductors': 'ضامّات الفخذ',
      'abductors': 'مبعّدات الفخذ',
      'calves': 'سمانة',
      'neck': 'رقبة',
      'full_body': 'الجسم كله',
      'cardio': 'كارديو',
      'other': '$muscle',
    });
    return '$_temp0';
  }

  @override
  String get coachingMusclesWorked => 'العضلات المستهدفة';

  @override
  String coachingAlsoWorks(String muscles) {
    return 'تعمل أيضًا: $muscles';
  }

  @override
  String get classScanButton => 'مسح رمز الحصة';

  @override
  String get classScanTitle => 'مسح رمز الحصة';

  @override
  String get classScanHint => 'وجّه الكاميرا نحو رمز الحصة المعروض.';

  @override
  String get classScanCameraFailed =>
      'تعذّر فتح الكاميرا. اسمح بالوصول إلى الكاميرا من الإعدادات وحاول مرة أخرى.';

  @override
  String get classScanNotClassCode => 'هذا ليس رمز تسجيل حضور حصة.';

  @override
  String get classScanExpired =>
      'انتهت صلاحية هذا الرمز. امسح الرمز المعروض مرة أخرى.';

  @override
  String get classScanDone => 'تم تسجيل حضورك في الحصة.';

  @override
  String classScanDoneCredits(int count) {
    return 'تم تسجيل حضورك في الحصة · المتبقي $count حصص';
  }

  @override
  String get trainingTab => 'تدريبي';

  @override
  String get trainingHomeHint => 'سجّل تمارينك وتابع تقدّمك';

  @override
  String get trainingLogWorkout => 'سجّل تمرين';

  @override
  String get trainingEditWorkout => 'تعديل التمرين';

  @override
  String get trainingTips => 'ليك';

  @override
  String get trainingRecords => 'أرقامك القياسية';

  @override
  String get trainingMyWorkouts => 'تماريني';

  @override
  String get trainingNoWorkouts =>
      'مفيش تمارين لسه. سجّل أول تمرين وهنتابع أرقامك.';

  @override
  String get coachNoteFromCoach => 'الكوتش';

  @override
  String get coachNoteBadge => 'الكوتش كتبلك ملاحظة';

  @override
  String coachNoteFrom(String coach) {
    return 'من $coach';
  }

  @override
  String get coachMyCoachTab => 'الكوتش بتاعي';

  @override
  String get coachNotesTitle => 'ملاحظات الكوتش';

  @override
  String get coachNotesEmpty =>
      'لما الكوتش يعلّق على تمرين، الملاحظة هتظهر هنا.';

  @override
  String get ptSessionsTitle => 'حصص التدريب الشخصي';

  @override
  String ptSessionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $count حصص',
      one: 'فاضل حصة واحدة',
      zero: 'مفيش حصص فاضلة',
    );
    return '$_temp0. الحصة بتتحسب لما تسجّل حضور في الريسبشن.';
  }

  @override
  String get ptBook => 'احجز';

  @override
  String get ptBookConfirmTitle => 'تحجز الميعاد ده؟';

  @override
  String ptBookConfirm(String when, int hours) {
    return '$when مع الكوتش. تقدر تلغي من التطبيق لحد $hours ساعة قبلها.';
  }

  @override
  String get ptBooked => 'اتحجز. نشوفك هناك!';

  @override
  String get ptCancel => 'إلغاء';

  @override
  String get ptCancelled => 'الحجز اتلغى';

  @override
  String ptCancelUntil(int hours) {
    return 'تقدر تلغي لحد $hours ساعة قبلها.';
  }

  @override
  String get ptCancelAskCoach => 'فات وقت الإلغاء من التطبيق. كلّم الكوتش.';

  @override
  String get ptFull => 'مليان';

  @override
  String get ptNoTimes => 'الكوتش لسه مفتحش مواعيد للأيام الجاية.';

  @override
  String get ptAllBooked =>
      'كل حجز بيحجزلك حصة من حصصك، وكلها محجوزة. استخدم حصة قبل ما تحجز تاني.';

  @override
  String get ptBookingNeedsPt =>
      'حجز مواعيد مع الكوتش محتاج باقة تدريب شخصي شغّالة.';

  @override
  String get ptStatusBooked => 'محجوز';

  @override
  String get ptStatusAttended => 'حضرت';

  @override
  String get ptStatusUsed => 'اتحسبت';

  @override
  String get ptStatusMissed => 'محضرتش';

  @override
  String get formClipsTitle => 'فيديوهات الأداء';

  @override
  String get formClipsSend => 'ابعت فيديو أداء';

  @override
  String formClipsHint(int days) {
    return 'صوّر مجموعة والكوتش هيراجع طريقتك. كل فيديو بيتمسح بعد $days يوم من إرساله.';
  }

  @override
  String get formClipsHintKept =>
      'صوّر مجموعة والكوتش هيراجع طريقتك. الفيديوهات بتفضل لحد ما تمسحها.';

  @override
  String get formClipsSheetHint => 'لازم تكون متصل بالنت لحد ما الفيديو يترفع.';

  @override
  String get formClipsExercise => 'التمرين (اختياري)';

  @override
  String get formClipsNote => 'سؤال للكوتش (اختياري)';

  @override
  String formClipsRecord(int seconds) {
    return 'صوّر (لحد $seconds ثانية)';
  }

  @override
  String get formClipsChoose => 'اختار فيديو';

  @override
  String get formClipsSending => 'بنبعت الفيديو…';

  @override
  String get formClipsSent => 'اتبعت للكوتش';

  @override
  String formClipsTooBig(int mb) {
    return 'الفيديو ده أكبر من $mb ميجا. صوّره 720p بـ 30 fps (شوف نصايح الكاميرا).';
  }

  @override
  String formClipsDeletesOn(String date) {
    return 'هيتمسح يوم $date';
  }

  @override
  String get formClipsWaiting => 'مستني الكوتش';

  @override
  String get formClipsDelete => 'امسح الفيديو';

  @override
  String get formClipsDeleteConfirm =>
      'تمسح الفيديو ده؟ الكوتش مش هيشوفه تاني.';

  @override
  String get formClipsUntitled => 'فيديو أداء';

  @override
  String get formClipsVideoRemoved => 'الكوتش مسح الفيديو. ملاحظته هتفضل هنا.';

  @override
  String formClipsLimits(int seconds, int mb) {
    return 'لحد $seconds ثانية و$mb ميجا. بنصغّر الفيديو لـ 720p قبل ما نبعته.';
  }

  @override
  String get formClipsTipsTitle => 'نصايح للكاميرا عشان فيديو صغير وواضح';

  @override
  String get formClipsTipsIos =>
      'الإعدادات ← الكاميرا ← تسجيل الفيديو ← 720p HD بـ 30 fps.\nالإعدادات ← الكاميرا ← التنسيقات ← الأكثر توافقًا (بيشتغل على أي كمبيوتر).\nاقفل HDR Video ووضع Cinematic وAction. ابعد عن 4K و60 fps.';

  @override
  String get formClipsTipsAndroid =>
      'من إعدادات الفيديو في الكاميرا اختار HD 720p (أو 1080p) بـ 30 fps.\nاقفل 4K و60 fps وHDR وSuper steady.';

  @override
  String get formClipsTipsFraming =>
      'صوّر من الجنب وجسمك كله باين، وخلي الموبايل ثابت (سنده على حاجة).';

  @override
  String formClipsTooLong(int seconds) {
    return 'الفيديو ده أطول من $seconds ثانية. قصّه أو صوّر واحد أقصر.';
  }

  @override
  String formClipsPreparing(int percent) {
    return 'بنجهز الفيديو… $percent%';
  }

  @override
  String formClipsSendingPercent(int percent) {
    return 'بنبعت… $percent%';
  }

  @override
  String get formClipsCancel => 'إلغاء';

  @override
  String get formClipsCancelled => 'الفيديو ما اتبعتش';

  @override
  String get formClipsUploadFailed => 'الرفع وقف. اتأكد من النت وجرب تاني.';

  @override
  String get trainingWaiting => 'لسه متبعتش';

  @override
  String get trainingWeekStreak => 'أسابيع متتالية';

  @override
  String get trainingVisits => 'زيارات';

  @override
  String trainingToMilestone(int left, int next) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left زيارة وتوصل لـ $next',
      few: '$left زيارات وتوصل لـ $next',
      two: 'زيارتين وتوصل لـ $next',
      one: 'زيارة واحدة وتوصل لـ $next',
    );
    return '$_temp0';
  }

  @override
  String get trainingMeasurementsHint => 'الوزن ونتايج الـ InBody';

  @override
  String get trainingPtHint => 'اتعرّف على الكوتشات وشوف النظام';

  @override
  String get trainingSeePt => 'شوف التدريب الشخصي';

  @override
  String trainingSeconds(int n) {
    return '$n ثانية';
  }

  @override
  String trainingMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String trainingKm(String n) {
    return '$n كم';
  }

  @override
  String trainingReps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عدة',
      few: '$n عدات',
      two: 'عدتين',
      one: 'عدة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get trainingSecondsLabel => 'ثواني';

  @override
  String get trainingMinutesLabel => 'دقايق';

  @override
  String get trainingKmLabel => 'كم';

  @override
  String get trainingTipRecordTitle => 'رقم قياسي جديد';

  @override
  String trainingTipRecord(String exercise, String set) {
    return '$exercise: $set. أحسن رقم ليك لحد دلوقتي.';
  }

  @override
  String trainingTipStallTitle(String exercise) {
    return '$exercise واقف مكانه';
  }

  @override
  String trainingTipStall(int days) {
    return 'أحسن رقم ليك من $days يوم. جرّب راحة أكتر، أو وزن أعلى بعدات أقل، أو شكل مختلف من التمرين.';
  }

  @override
  String get trainingTipWeightTitle => 'وزنك ثابت';

  @override
  String trainingTipWeight(int days) {
    return 'متغيّرش من $days يوم. لو عايزه يتغيّر، ابدأ بالأكل.';
  }

  @override
  String trainingTipNoPlanTitle(int visits) {
    return '$visits زيارة في 30 يوم';
  }

  @override
  String get trainingTipNoPlan =>
      'إنت ملتزم. خطة معمولة ليك هتخلّي الزيارات دي تفرق أكتر.';

  @override
  String trainingTipStreakTitle(int weeks) {
    return '$weeks أسبوع ورا بعض';
  }

  @override
  String get trainingTipStreak => 'اتمرنت كل أسبوع. كمّل.';

  @override
  String get trainingPrivacy =>
      'محدش بيشوف ده غيرك. لو بدأت تدريب شخصي، الكوتش هيشوف كمان التمارين والقياسات اللي سجّلتها قبل كده.';

  @override
  String get trainingPrivacyPt =>
      'الكوتش بيشوف التمارين اللي بتسجّلها هنا طول ما تدريبك الشخصي شغّال.';

  @override
  String get trainingMeasurementPrivacy =>
      'الكوتش بيشوف قياساتك بس طول ما عندك تدريب شخصي، وده بيشمل القياسات اللي سجّلتها قبل ما تبدأ.';

  @override
  String get trainingName => 'الاسم (اختياري)';

  @override
  String get trainingNameHint => 'يوم الرجل';

  @override
  String get trainingAddExercise => 'إضافة تمرين';

  @override
  String get trainingRemoveExercise => 'حذف التمرين';

  @override
  String get trainingAddSet => 'إضافة مجموعة';

  @override
  String trainingRemoveSet(int n) {
    return 'حذف المجموعة $n';
  }

  @override
  String get homeRenew => 'جدّد باقتك';

  @override
  String get trainingDraftTitle => 'تكمّل تمرينك؟';

  @override
  String get trainingDraftBody => 'بدأت تسجّل تمرين ومحفظتوش.';

  @override
  String get trainingDraftDiscard => 'ابدأ من الأول';

  @override
  String get trainingDraftContinue => 'كمّل';

  @override
  String get trainingCopyLast => 'انسخ آخر تمرين';

  @override
  String get trainingSearchExercise => 'دوّر على تمرين';

  @override
  String get trainingRecentExercises => 'آخر تمارين';

  @override
  String get trainingAllExercises => 'مكتبة التمارين';

  @override
  String get trainingNoExercises => 'مفيش تمارين بالاسم ده';

  @override
  String get trainingShowMore => 'اعرض أكتر';

  @override
  String get trainingAddOneExercise => 'ضيف تمرين واحد على الأقل';

  @override
  String get trainingFillSets => 'املا كل المجموعات أو احذف الفاضي';

  @override
  String get trainingFillIn => 'املا ده';

  @override
  String get trainingSaved => 'اتحفظ';

  @override
  String get trainingNotSaved =>
      'النظام مقدرش يحفظ التمرين. راجع التاريخ والتمارين.';

  @override
  String get trainingDeleteTitle => 'تحذف التمرين ده؟';

  @override
  String get trainingDeleted => 'التمرين اتحذف';

  @override
  String get trainingLeaveTitle => 'تخرج من غير حفظ؟';

  @override
  String get trainingLeaveBody => 'اللي كتبته هيضيع.';

  @override
  String get trainingLeave => 'خروج';

  @override
  String get ptHowTitle => 'النظام إيه';

  @override
  String get ptHowPlanTitle => 'خطة معمولة ليك';

  @override
  String get ptHowPlan => 'الكوتش بيكتب تمارينك ويعدّلها كل ما تتحسّن.';

  @override
  String get ptHowSessionsTitle => 'جلسات فردية';

  @override
  String get ptHowSessions => 'بتتمرن مع الكوتش ويصلّحلك الأداء.';

  @override
  String get ptHowFollowTitle => 'حد بيتابعك';

  @override
  String get ptHowFollow => 'الكوتش بيشوف اللي بتسجّله ويقولك تغيّر إيه.';

  @override
  String get ptSampleTitle => 'نموذج ليوم تمرين';

  @override
  String get ptSampleNote => 'ده مثال بس. خطتك الكوتش هيكتبها.';

  @override
  String get ptSampleSquat => 'سكوات';

  @override
  String get ptSampleSquatSets => '4 مجموعات × 6–8 · راحة دقيقتين';

  @override
  String get ptSampleBench => 'بنش برس';

  @override
  String get ptSampleBenchSets => '3 مجموعات × 8–10 · راحة 90 ثانية';

  @override
  String get ptSampleRow => 'سحب أرضي';

  @override
  String get ptSampleRowSets => '3 مجموعات × 10–12 · راحة 90 ثانية';

  @override
  String get ptSamplePlank => 'بلانك';

  @override
  String get ptSamplePlankSets => '3 مجموعات × 45 ثانية · راحة دقيقة';

  @override
  String get ptCoachesTitle => 'الكوتشات';

  @override
  String get ptYourCoachTitle => 'الكوتش بتاعك';

  @override
  String get ptNoCoachYet => 'لسه مفيش كوتش مرتبط بيك. الجيم هيختارلك كوتش.';

  @override
  String get ptCertificates => 'الشهادات';

  @override
  String get ptResults => 'نتايج العملاء';

  @override
  String get ptAskButton => 'مهتم بالتدريب الشخصي';

  @override
  String get ptAskTitle => 'تسأل عن التدريب الشخصي؟';

  @override
  String get ptAskBody =>
      'الجيم هيتواصل معاك، من غير رسوم ومن غير التزام. لو بدأت، الكوتش هيشوف التمارين والقياسات اللي سجّلتها قبل كده.';

  @override
  String get ptAskConfirm => 'أيوه، كلموني';

  @override
  String get ptStatusActive => 'تدريبك الشخصي شغّال.';

  @override
  String get ptStatusPending => 'طلبك وصل. الجيم هيتواصل معاك.';

  @override
  String ptStatusAssigned(String coach) {
    return '$coach هو الكوتش بتاعك وهيكلمك عن التدريب الشخصي.';
  }

  @override
  String get ptStatusAssignedNoName => 'كوتش هيكلمك عن التدريب الشخصي.';

  @override
  String get ptStatusDeclined =>
      'التدريب الشخصي مكنش متاح المرة اللي فاتت. ممكن تسأل تاني.';

  @override
  String ptStatusDeclinedNote(String note) {
    return 'رد الجيم: $note';
  }

  @override
  String get profilePhotoTitle => 'صورتك';

  @override
  String get profilePhotoHint =>
      'هذه الصورة تظهر لك وحدك في التطبيق. تحتفظ الصالة بصورتها الخاصة لتسجيل الدخول.';

  @override
  String get profilePhotoCamera => 'التقط صورة';

  @override
  String get profilePhotoGallery => 'اختر صورة';

  @override
  String get profilePhotoView => 'عرض الصورة';

  @override
  String get profilePhotoEdit => 'قص أو تدوير';

  @override
  String get profilePhotoRotate => 'تدوير';

  @override
  String get profilePhotoEditHint =>
      'اسحب لتحريك الصورة، وقرّب بإصبعين للتكبير.';

  @override
  String get profilePhotoLoadFailed => 'تعذّر تحميل صورتك. حاول مرة أخرى.';

  @override
  String get profilePhotoRemove => 'إزالة الصورة';

  @override
  String get profilePhotoSaved => 'تم حفظ الصورة';

  @override
  String get profilePhotoRemoved => 'تمت إزالة الصورة';

  @override
  String get checkInTitle => 'المتابعة الأسبوعية';

  @override
  String get checkInNeedsPt => 'المتابعة الأسبوعية لأعضاء التدريب الشخصي.';

  @override
  String get checkInHint =>
      'قول لمدربك الأسبوع ده كان عامل إزاي. 1 قليل و5 عالي.';

  @override
  String get checkInEnergy => 'الطاقة';

  @override
  String get checkInSleep => 'النوم';

  @override
  String get checkInStress => 'التوتر';

  @override
  String get checkInWeight => 'الوزن بالكيلو (اختياري)';

  @override
  String get checkInComment => 'حاجة عايز مدربك يعرفها؟ (اختياري)';

  @override
  String get checkInSend => 'ابعت لمدربي';

  @override
  String get checkInUpdate => 'تعديل المتابعة';

  @override
  String get checkInSent => 'المتابعة اتبعتت لمدربك';

  @override
  String get checkInDone => 'بعت متابعة الأسبوع ده';

  @override
  String get checkInEdit => 'تعديل';

  @override
  String get checkInLastWeek => 'رد مدربك على آخر متابعة';

  @override
  String get checkInWeightInvalid => 'اكتب وزن بين 20 و400 كيلو، أو سيبه فاضي.';

  @override
  String get reportTitle => 'التقرير الشهري';

  @override
  String get reportSubtitle => 'شهرك مع مدربك';

  @override
  String get reportNeedsPt => 'التقرير الشهري للشهور اللي فيها تدريب شخصي.';

  @override
  String get reportPtSessions => 'حصص التدريب الشخصي';

  @override
  String get reportVisits => 'زيارات الجيم';

  @override
  String get reportWorkouts => 'تمارين اتسجلت';

  @override
  String get reportRecords => 'أرقام قياسية جديدة';

  @override
  String get reportPlanFollowed => 'الالتزام بخطة التمرين';

  @override
  String get reportMealsFollowed => 'الالتزام بخطة الأكل';

  @override
  String get reportWeight => 'الوزن (كجم)';

  @override
  String reportWeightChange(String start, String end) {
    return '$start → $end';
  }

  @override
  String reportNewRecords(String names) {
    return 'أرقام قياسية جديدة: $names';
  }

  @override
  String renewFewSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقي $count حصص تدريب شخصي',
      two: 'باقي حصتين تدريب شخصي',
      one: 'باقي حصة تدريب شخصي واحدة',
      zero: 'مفيش حصص تدريب شخصي باقية',
    );
    return '$_temp0';
  }

  @override
  String renewEnding(String date, int count) {
    return 'التدريب الشخصي بيخلص يوم $date وباقي $count حصص متستخدمتش';
  }

  @override
  String renewProgress(String items) {
    return 'من ساعة ما بدأت: $items.';
  }

  @override
  String renewWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تمارين',
      two: 'تمرينين',
      one: 'تمرين واحد',
    );
    return '$_temp0';
  }

  @override
  String renewPtSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حصص تدريب شخصي',
      two: 'حصتين تدريب شخصي',
      one: 'حصة تدريب شخصي واحدة',
    );
    return '$_temp0';
  }

  @override
  String renewRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أرقام قياسية جديدة',
      two: 'رقمين قياسيين جداد',
      one: 'رقم قياسي جديد',
    );
    return '$_temp0';
  }

  @override
  String renewWeight(String change) {
    return '$change كجم';
  }

  @override
  String get renewButton => 'اطلب تجديد التدريب الشخصي';

  @override
  String get renewRequested =>
      'الطلب اتبعت. مدربك والجيم هيتواصلوا معاك للتجديد.';

  @override
  String get helpTitle => 'المساعدة والشروحات';

  @override
  String get helpSearch => 'دوّر في الشروحات';

  @override
  String get helpNoResults => 'مفيش شروحات مطابقة للبحث.';

  @override
  String tourStepOf(int current, int total) {
    return 'خطوة $current من $total';
  }

  @override
  String get tourNext => 'التالي';

  @override
  String get tourSkip => 'تخطي';

  @override
  String get tourDone => 'تمام';

  @override
  String get tourClose => 'إغلاق';

  @override
  String get tourOfferTitle => 'تحب تاخد جولة سريعة؟';

  @override
  String get tourOfferBody =>
      'جولة قصيرة في التطبيق توريك كل حاجة فين. تقدر تبدأها تاني في أي وقت من الحساب > المساعدة والشروحات.';

  @override
  String get tourOfferStart => 'ابدأ الجولة';

  @override
  String get tourOfferLater => 'مش دلوقتي';

  @override
  String get tourSecGettingStarted => 'البداية';

  @override
  String get tourSecHome => 'الرئيسية وتسجيل الحضور';

  @override
  String get tourSecPackages => 'الباقات والدفع';

  @override
  String get tourSecClasses => 'الكلاسات';

  @override
  String get tourSecOrders => 'الطلبات';

  @override
  String get tourSecCoaching => 'التدريب مع الكوتش';

  @override
  String get tourSecTraining => 'تمريني';

  @override
  String get tourSecAccount => 'الحساب';

  @override
  String get tourOverviewTitle => 'جولة في التطبيق';

  @override
  String get tourOverviewSub => 'كل تاب بيعمل إيه';

  @override
  String get tourNavWelcome => 'ابدأ من هنا. شوف الجيم بيقدم إيه وإزاي تشترك.';

  @override
  String get tourNavHome =>
      'الكود بتاعك للاستقبال، باقتك بسرعة، والنهارده في الجيم.';

  @override
  String get tourNavCoaching =>
      'خطط التمرين والتغذية من الكوتش، والمتابعة الأسبوعية.';

  @override
  String get tourNavShop => 'اتفرج على باقات الجيم والكلاسات بالحصة.';

  @override
  String get tourNavSchedule => 'شوف جدول الكلاسات واحجز مكانك.';

  @override
  String get tourNavActivity => 'باقاتك وحضورك وحجوزاتك وطلباتك في مكان واحد.';

  @override
  String get tourNavPackages => 'باقاتك: فاضل لك قد إيه وكل باقة بتخلص إمتى.';

  @override
  String get tourNavCheckIns => 'كل زيارة سجلت فيها حضور في الجيم.';

  @override
  String get tourNavTraining => 'سجّل تمارينك بنفسك وتابع تقدمك.';

  @override
  String get tourNavAccount => 'بياناتك واللغة والشكل وكلمة السر والمساعدة دي.';

  @override
  String get tourHelpButtonTitle => 'مساعدة في كل شاشة';

  @override
  String get tourHelpButtonBody =>
      'دوس على ؟ عشان تشوف شروحات الشاشة اللي إنت فيها. في أول تبويب هتلاقي كل الشروحات وتقدر تدوّر فيها. وموجودة كمان في الحساب > المساعدة والشروحات.';

  @override
  String get tourPhotoTitle => 'صورتك الشخصية';

  @override
  String get tourPhotoSub => 'ضيف صورتك أو غيّرها';

  @override
  String get tourPhotoBody =>
      'دوس على صورتك عشان تصوّر، أو تختار صورة من موبايلك. ولما يبقى عندك صورة هتلاقي كمان «عرض الصورة» و«قص أو تدوير» و«إزالة الصورة». إنت بس اللي بتشوفها. صورة الجيم بتاعة الحضور حاجة منفصلة.';

  @override
  String get tourLangTitle => 'اللغة والشكل';

  @override
  String get tourLangSub => 'عربي أو إنجليزي، فاتح أو غامق';

  @override
  String get tourLangBody => 'اختار عربي أو إنجليزي، أو خليها زي لغة موبايلك.';

  @override
  String get tourAppearanceBody =>
      'اختار فاتح أو غامق، أو خليه زي إعداد موبايلك.';

  @override
  String get tourPasswordSub => 'غيّر كلمة سر التطبيق';

  @override
  String get tourPasswordBody =>
      'افتح دي عشان تحط كلمة سر جديدة. هتحتاج كلمة السر الحالية.';

  @override
  String get tourQrTitle => 'كارت الدخول بتاعك';

  @override
  String get tourQrSub => 'اعرض كود QR في الاستقبال';

  @override
  String get tourQrBody =>
      'اعرض كود QR ده في الاستقبال عشان تسجل حضورك. دوس عليه عشان يكبر ويبقى أسهل في المسح. بيشتغل من غير نت كمان، طالما التطبيق اتفتح مرة وفيه نت.';

  @override
  String get tourScanSub => 'سجّل حضورك في الكلاس بكود QR';

  @override
  String get tourScanBody =>
      'وإنت في الكلاس، دوس هنا ووجّه الكاميرا على بوستر الـ QR بتاع الكلاس. كده حضورك اتسجل في الكلاس. لو الكلاس بيتخصم من رصيدك، هتشوف فاضلك كام.';

  @override
  String get tourHomeTitle => 'الشاشة الرئيسية';

  @override
  String get tourHomeSub => 'باقتك وزحمة الجيم وإيه اللي جاي';

  @override
  String get tourHomePackageTitle => 'باقتك بسرعة';

  @override
  String get tourHomePackageBody =>
      'باقتك الحالية: الحصص الفاضلة والأيام الفاضلة وإمتى بتخلص. كارت الدخول بتاعك تحتها على طول. لو اشتراكك متجمد أو موقوف، هيظهر تنبيه فوق. ولما تقرّب تخلص، هيظهر هنا زرار التجديد. اسحب لتحت عشان تحدّث.';

  @override
  String get tourHomeBusyBody =>
      'الجيم مليان قد إيه دلوقتي، وكام عضو موجود، وأوقات الذروة المعتادة. لو الجيم له أكتر من فرع، اختار الفرع اللي بتروحه.';

  @override
  String get tourHomeNextClassBody =>
      'أقرب كلاس حجزته، بميعاده وهل اتدفع ولا لأ.';

  @override
  String get tourHomePtBody => 'حصص التدريب الشخصي الفاضلة لك، وإمتى بتنتهي.';

  @override
  String get tourShopTitle => 'اتفرج على الباقات';

  @override
  String get tourShopBody =>
      'كل اللي الجيم بيبيعه هنا. لو الباقات متقسمة مجموعات، افتح مجموعة عشان تشوف باقاتها وتدوّر فيها بالاسم.';

  @override
  String get tourOpenPackageTitle => 'افتح باقة';

  @override
  String get tourOpenPackageBody =>
      'دوس على أي باقة عشان تشوف سعرها وفيها إيه والفروع اللي تقدر تستخدمها فيها.';

  @override
  String get tourDetailTitle => 'السعر والمميزات';

  @override
  String get tourDetailBody =>
      'السعر، وهتاخد إيه، والفروع اللي تقدر تستخدمها فيها.';

  @override
  String get tourDetailReceptionBody =>
      'السعر، وهتاخد إيه، والفروع اللي تقدر تستخدمها فيها. عشان تشترك، روح الاستقبال والفريق هيظبطهالك.';

  @override
  String get tourBrowseTitle => 'شوف الباقات';

  @override
  String get tourBrowseSub => 'الأسعار وكل باقة فيها إيه';

  @override
  String get tourBuyTitle => 'اشتري باقة';

  @override
  String get tourBuySub => 'اختار باقة وادفع من التطبيق';

  @override
  String get tourPayChooseBody =>
      'اختار هتدفع إزاي. الزرار اللي تحت بيتغير على حسب اختيارك.';

  @override
  String get tourPayCardTitle => 'الدفع بالكارت';

  @override
  String get tourPayCardBody =>
      'ادفع على صفحة الدفع الآمنة بتاعة الجيم. باقتك بتبقى جاهزة أول ما الدفع يتم. لو الدفع ماتمش، تقدر تحاول تاني.';

  @override
  String get tourPayInstapayTitle => 'الدفع بإنستاباي';

  @override
  String tourPayInstapayBody(int hours) {
    return 'حوّل المبلغ بإنستاباي، وبعدين ابعت سكرين شوت التحويل هنا خلال $hours ساعة. الجيم بيراجعه ويفعّل باقتك.';
  }

  @override
  String get tourPayAtGymTitle => 'الدفع في الجيم';

  @override
  String tourPayAtGymBody(int hours) {
    return 'اطلب من هنا وادفع في الاستقبال. الاستقبال بيحجزلك الباقة $hours ساعة.';
  }

  @override
  String get tourMyPackagesTitle => 'باقاتك';

  @override
  String get tourMyPackagesSub =>
      'الحصص الفاضلة ومواعيد الانتهاء ورصيد الكلاسات';

  @override
  String get tourMyPackagesBody =>
      'كل الباقات اللي كانت معاك، الأحدث الأول: الحصص الفاضلة، وتاريخ البداية والنهاية، ورصيد كل كلاس، وأيام التجميد، ودعوات الضيوف. لما تشتري باقة هتظهر هنا.';

  @override
  String get tourCheckInsTitle => 'حضورك';

  @override
  String get tourCheckInsSub => 'كل زيارة، شهر بشهر';

  @override
  String get tourCheckInsBody =>
      'كل مرة سجلت حضور، للجيم أو كلاس أو تدريب شخصي، متقسمة بالشهر مع العدد. زياراتك هتظهر هنا بعد أول تسجيل حضور.';

  @override
  String get tourBookTitle => 'احجز كلاس';

  @override
  String get tourBookSub => 'اختار يوم واحجز مكانك';

  @override
  String get tourDaysTitle => 'اختار يوم';

  @override
  String get tourDaysBody =>
      'اتنقل بين الأيام الجاية. الأيام اللي فيها كلاسات بتظهر بلون واضح.';

  @override
  String tourBookBody(int days, int count) {
    return 'كل كلاس بيوضح الميعاد والكوتش والأماكن الفاضلة. دوس احجز عشان تحجز مكانك. تقدر تحجز لحد $days يوم قدام، ويبقى معاك لحد $count حجوزات في نفس الوقت.';
  }

  @override
  String get tourWaitlistTitle => 'قائمة الانتظار';

  @override
  String get tourWaitlistSub => 'لما الكلاس يكون كامل';

  @override
  String get tourWaitlistBody =>
      'لما الكلاس يكون كامل، تقدر تدخل قائمة الانتظار بدل الحجز وتشوف ترتيبك. لو مكان فضي، بنحجزهولك وقت قصير ونبعتلك إشعار. دوس «احجز المكان» قبل ما العداد يخلص. تقدر تخرج من قائمة الانتظار في أي وقت، وهي بتقفل قبل الكلاس بساعة.';

  @override
  String get tourDropInTitle => 'احضر كلاس بالحصة';

  @override
  String get tourDropInSub => 'ادفع لكلاس واحد من غير باقة';

  @override
  String get tourDropInPricesBody =>
      'أسعار الزيارة الواحدة أو الكلاس الواحد، من غير اشتراك.';

  @override
  String get tourDropInBody =>
      'الكلاس اللي مش في باقتك بيظهر بسعر الحصة. احجزه زي أي كلاس.';

  @override
  String get tourDropInCard => 'تقدر تدفع بالكارت من التطبيق.';

  @override
  String get tourDropInAtGym => 'تقدر تدفع في الاستقبال لما توصل.';

  @override
  String get tourMyBookingsTitle => 'حجوزاتك';

  @override
  String get tourMyBookingsSub => 'الكلاسات الجاية واللي فاتت، والإلغاء';

  @override
  String get tourMyBookingsBody =>
      'الكلاسات الجاية الأول، وبعدها اللي فاتت. كل حجز بيوضح هل هو مؤكد ولا لسه محتاج دفع. كلاساتك هتظهر هنا أول ما تحجز. واللي فات بيوضح حضرت ولا فاتك.';

  @override
  String get tourCancelBody =>
      'دوس إلغاء الحجز على الكارت عشان مكانك يروح لحد تاني. لو الكلاس مدفوع، كلّم الجيم بدل كده.';

  @override
  String get tourOrdersTitle => 'طلباتك';

  @override
  String get tourOrdersSub => 'كود الطلب والحالة والدفع';

  @override
  String get tourOrdersBody =>
      'كل باقة أو كلاس طلبته من التطبيق، بحالته. لو هتدفع في الاستقبال أو بإنستاباي، قول كود الطلب الكبير.';

  @override
  String get tourOrdersPayBody =>
      'الطلب اللي لسه محتاج دفع بيوريك تعمل إيه: ادفع دلوقتي للكارت، أو ابعت سكرين شوت لإنستاباي، أو لحد إمتى الاستقبال حاجزه.';

  @override
  String get tourFreezeSub => 'وقّف باقتك فترة';

  @override
  String get tourFreezeBody =>
      'اطلب من الجيم يجمّد باقتك كام يوم، في حدود أيام التجميد اللي في باقتك. الجيم بيرد عليك في التطبيق. اختار تاريخ البداية وعدد الأيام، وضيف ملاحظة لو تحب.';

  @override
  String get tourPtRequestSub => 'اطلب حصة تدريب شخصي';

  @override
  String get tourPtRequestBody =>
      'قول للجيم إمتى تحب تاخد حصة تدريب شخصي. الفريق هيتواصل معاك يرتبها.';

  @override
  String get tourOpenCoachingBody =>
      'خطط الكوتش بتاعك هنا. دوس عشان تفتح التدريب مع الكوتش.';

  @override
  String get tourOpenTrainingBody =>
      'تمارينك اللي بتعملها لوحدك هنا. دوس عشان تفتح تمريني.';

  @override
  String get tourCoachTodayTitle => 'خطة النهارده';

  @override
  String get tourCoachTodaySub => 'تمرين ووجبات النهارده';

  @override
  String get tourCoachTodayBody =>
      'تمرين ووجبات النهارده من الكوتش. علّم على اللي عملته؛ بيتحفظ لوحده حتى من غير نت. تقدر ترجع لحد 7 أيام تكمّل اللي فاتك.';

  @override
  String get tourCoachPlanTitle => 'خطتك كاملة';

  @override
  String get tourCoachPlanSub => 'كل أيام التمرين وخطط الأكل';

  @override
  String get tourCoachPlanBody =>
      'خطتك كلها في مكان واحد: كل أيام التمرين في الأسبوع، وكل يوم أكل بوجباته وأهدافه. دوس على اليوم عشان يفتح، وبعدين على التمرين عشان تشوف بيتعمل إزاي.';

  @override
  String get tourMyCoachSub =>
      'الملاحظات وفيديوهات الأداء والمتابعة وحصص التدريب';

  @override
  String get tourMyCoachBody =>
      'الكوتش بتاعك وملاحظاته على تمارينك. مع التدريب الشخصي تقدر كمان تبعت فيديوهات لأدائك، وتملا المتابعة الأسبوعية، وتحجز حصة في وقت فاضي عند الكوتش.';

  @override
  String get tourLogSub => 'سجّل تمرين عملته لوحدك';

  @override
  String get tourLogBody =>
      'دوس هنا عشان تسجل تمرين: اكتب له اسم لو تحب، واختار اليوم، وضيف التمارين واكتب المجموعات.';

  @override
  String get tourPtPreviewTitle => 'التدريب الشخصي';

  @override
  String get tourPtPreviewSub => 'اعرف التدريب الشخصي شغال إزاي وشوف الكوتشز';

  @override
  String get tourPtPreviewBody =>
      'شوف التدريب الشخصي هنا شغال إزاي، وخطة مثال، والكوتشز. لو مهتم، قول للجيم من هناك.';

  @override
  String get tourProgressSub => 'القياسات ومسح InBody وأيامك المتتالية';

  @override
  String get tourProgressBody =>
      'قياسات جسمك، زي نتايج InBody، موجودة هنا. دوس عشان تفتحها.';

  @override
  String get tourGuestSub => 'إزاي تشترك في الجيم';

  @override
  String get tourGuestBody =>
      'إنت متسجل ضيف دلوقتي. روح الاستقبال واختار باقة عشان تبقى عضو.';

  @override
  String get tourGuestShopBody =>
      'إنت متسجل ضيف دلوقتي. دوس على «تصفّح الباقات» عشان تشوف الجيم بيقدم إيه وتبقى عضو.';

  @override
  String get tourGuestWaysTitle => 'طرق الاشتراك';

  @override
  String get tourGuestWaysBody => 'فريق الاستقبال يساعدك تختار باقة.';

  @override
  String get tourGuestWhatsappBody => 'دوس على سطر واتساب عشان تكلم الجيم.';

  @override
  String get tourGuestScheduleBody => 'وتقدر كمان تفتح جدول الكلاسات من هنا.';

  @override
  String get tourContactTitle => 'كلّم الجيم';

  @override
  String get tourContactSub => 'رقم واتساب بتاع الجيم';

  @override
  String get tourContactBody =>
      'رقم واتساب بتاع الجيم هنا في أول المتجر. دوس عليه مطوّل عشان تنسخه.';

  @override
  String get tourNotifyTitle => 'الإشعارات';

  @override
  String get tourNotifySub => 'الجيم بيبلغك بإيه، وبأي لغة';

  @override
  String get tourNotifyBody =>
      'التطبيق بيبعتلك إشعارات عن حاجات زي الطلبات والحجوزات ورسايل الجيم. دوس على الإشعار يفتحلك الشاشة المناسبة. الإشعارات بتوصل باللغة اللي تختارها هنا. عشان تشغلها أو تقفلها، ادخل على إعدادات موبايلك.';

  @override
  String get tourCardTitle => 'لو معاك كارت دخول';

  @override
  String get tourCardBody =>
      'بعض الجيمات بتديك كارت تلمسه على الجهاز عند الدخول. لو ممكن تكون جاي لأكتر من حاجة، التطبيق هيسألك جاي لإيه: كلاس حاجزه، أو تدريب شخصي، أو الجيم. اختار واحدة وحضورك يتسجل.';

  @override
  String get tourBranchesTitle => 'اختار الفرع';

  @override
  String get tourBranchesBody =>
      'اعرض كلاسات كل الفروع، أو الفرع اللي بتروحه بس.';

  @override
  String get tourSeeScheduleTitle => 'شوف الكلاسات';

  @override
  String get tourSeeScheduleSub => 'المواعيد والكوتشز والفروع';

  @override
  String get tourSeeScheduleBody =>
      'كل كلاس بيوضح ميعاده ومدته والكوتش والفرع. عشان تحجز مكان، روح الاستقبال.';

  @override
  String get tourBookingPayBody =>
      'لو اخترت تدفع لكلاس بالكارت وماكملتش، دوس «ادفع الآن» على الحجز. مكانك محجوز لوقت قصير بس.';

  @override
  String get tourOrdersInstapayBody =>
      'افتح الطلب عشان تنسخ بيانات إنستاباي بتاعة الجيم وكود الطلب. اكتب الكود في ملاحظة التحويل، وبعدين ابعت السكرين شوت. لو الجيم ماقبلهاش، هتشوف السبب وتقدر تبعت واحدة جديدة. لو الجيم حاطط رابط للدفع، زرار «افتح إنستاباي» يوديك عليه على طول.';

  @override
  String get tourOrdersCancelBody =>
      'غيّرت رأيك؟ طول ما الطلب لسه مستني الدفع، دوس «إلغاء الطلب» عليه.';

  @override
  String get tourRequestsTitle => 'تابع طلباتك من الجيم';

  @override
  String get tourRequestsSub => 'رد الجيم، والإلغاء';

  @override
  String get tourRequestsBody =>
      'كل طلب تجميد أو تدريب شخصي بعته، بحالته ورد الجيم. طول ما الطلب مستني، تقدر تلغيه. طلباتك هتظهر هنا أول ما تبعت طلب.';

  @override
  String get tourSetsTitle => 'سجّل مجموعاتك';

  @override
  String get tourSetsSub => 'العدّات والوزن وعداد الراحة والأيام اللي فاتت';

  @override
  String get tourSetsBody =>
      'علّم على كل مجموعة لما تخلصها، واكتب العدّات والوزن اللي عملتهم فعلاً. الكوتش بتاعك بيشوفهم. في يوم الراحة، تقدر تختار تمرين وتتمرن برضه.';

  @override
  String get tourRestBody =>
      'لو التمرين له وقت راحة، العداد بيبدأ أول ما تعلّم على مجموعة. دوس «تخطّي» لو جاهز قبلها.';

  @override
  String get tourDaysBackTitle => 'فاتك يوم؟';

  @override
  String get tourDaysBackBody =>
      'استخدم الأسهم عشان ترجع لحد 7 أيام وتسجل اللي عملته.';

  @override
  String get tourHowToTitle => 'التمرين بيتعمل إزاي';

  @override
  String get tourHowToSub => 'صور والجهاز والخطوات ونصايح';

  @override
  String get tourHowToBody =>
      'دوس على التمرين اللي عليه علامة المعلومات عشان تشوف الصور والعضلات اللي بيشغلها والجهاز والخطوات والنصايح. بعضها له فيديو كمان. تحت الاسم ممكن تلاقي وقت الراحة وسرعة الأداء. التمارين اللي عليها نفس الحرف بتتعمل مع بعض.';

  @override
  String get tourMealsTitle => 'علّم على وجباتك';

  @override
  String get tourMealsSub => 'الوجبات والبدائل وأهداف اليوم';

  @override
  String get tourMealsBody =>
      'علّم على الوجبة كلها، أو على اللي أكلته منها بس. السطر اللي بيبدأ بـ \"أو\" ده بديل تقدر تاكله مكانه.';

  @override
  String get tourRingsTitle => 'السعرات والأهداف';

  @override
  String get tourRingsBody =>
      'الدواير بتتملي وإنت بتعلّم على الوجبات: السعرات والبروتين والكارب والدهون قصاد أهداف اليوم من الكوتش.';

  @override
  String get tourOpenMyCoachBody =>
      'كل حاجة بينك وبين الكوتش في التاب ده. دوس عشان يفتح.';

  @override
  String get tourNotesBody =>
      'ملاحظات الكوتش على تمارينك بتظهر هنا، الأحدث الأول.';

  @override
  String get tourRenewTitle => 'جدّد التدريب الشخصي';

  @override
  String get tourRenewBody =>
      'لما التدريب الشخصي يقرب يخلص، الكارت ده بيوريك تقدمك لحد دلوقتي. دوس على الزرار عشان تطلب التجديد، والجيم هيتواصل معاك.';

  @override
  String get tourPtBookTitle => 'احجز حصة تدريب شخصي';

  @override
  String get tourPtBookSub => 'اختار وقت فاضي عند الكوتش';

  @override
  String get tourPtBookBody =>
      'الأوقات الفاضية عند الكوتش متقسمة بالأيام. دوس على وقت عشان تحجزه. الحجز بيمسك حصة من حصصك، وبتتحسب لما تسجل حضورك. حجوزاتك كمان بتظهر هنا، وتقدر تلغي الحجز لحد الوقت المكتوب عليه. وهتشوف كمان فاضلك كام حصة وآخر حصصك.';

  @override
  String get tourWeeklyTitle => 'المتابعة الأسبوعية';

  @override
  String get tourWeeklySub => 'قول للكوتش أسبوعك كان عامل إزاي';

  @override
  String get tourWeeklyBody =>
      'قيّم طاقتك ونومك والضغط من 1 لـ 5، وضيف وزنك أو تعليق لو تحب، وبعدين ابعت. تقدر تعدّلها في نفس الأسبوع. رد الكوتش بيظهر هنا.';

  @override
  String get tourClipsTitle => 'ابعت فيديو لأدائك';

  @override
  String get tourClipsSub => 'خلي الكوتش يراجع أداءك';

  @override
  String get tourClipsBody =>
      'صوّر مجموعة أو اختار فيديو، وضيف اسم التمرين وملاحظة لو تحب. خليك متصل بالنت لحد ما يترفع. ملاحظة الكوتش بتظهر تحت الفيديو، وتقدر تمسح أي فيديو في أي وقت. نصايح التصوير وأقصى مدة بيظهروا قبل ما تبدأ، وتقدر تلغي وهو بيتبعت.';

  @override
  String get tourReportBody =>
      'افتح ده عشان تشوف شهرك مع الكوتش: الحصص والزيارات والتمارين والأرقام الجديدة ومشيت على الخطة قد إيه وملاحظات الكوتش. اختار شهر قديم من فوق. وكمان الوجبات وتغيّر وزنك والمتابعات الأسبوعية لو موجودة.';

  @override
  String get tourLogTipsTitle => 'سجّل أسرع';

  @override
  String get tourLogTipsBody =>
      'ابدأ بنسخة من آخر تمرين، أو دوّر في مكتبة التمارين. التمرين اللي عملته قبل كده بيبدأ بآخر أرقامه. مفيش نت؟ التمرين بيستنى على موبايلك ويترفع بعدين. ولو التطبيق قفل قبل ما تحفظ، تقدر تكمّل من مكان ما وقفت.';

  @override
  String get tourTrainProgTitle => 'تمرينك لحد دلوقتي';

  @override
  String get tourTrainProgSub =>
      'الأسابيع المتتالية والنصايح والأرقام والتمارين القديمة';

  @override
  String get tourStreakBody =>
      'اتمرنت كام أسبوع ورا بعض، وعدد زياراتك، وفاضل كام زيارة للهدف اللي بعده.';

  @override
  String get tourTipsBody =>
      'نصايح قصيرة من تمرينك إنت، زي رقم جديد أو تمرين وزنه ثابت بقاله فترة.';

  @override
  String get tourRecordsBody =>
      'أحسن مجموعة ليك في كل تمرين، واليوم اللي عملتها فيه.';

  @override
  String get tourWorkoutsBody =>
      'كل تمرين سجلته، وعليه علامة لو الكوتش ساب ملاحظة. دوس على أي تمرين من آخر 30 يوم عشان تعدّله أو تمسحه.';

  @override
  String get tourHistoryBody =>
      'أيامك المتتالية والأيام اللي اتحركت فيها. كل ما اللون يبقى أغمق، تبقى عملت أكتر من خطة اليوم.';

  @override
  String get tourAddMeasureBody =>
      'اكتب وزنك وأي أرقام تانية، أو امسح ورقة InBody بالكاميرا أو صورة أو PDF. التطبيق بيملا الأرقام؛ راجع كل رقم قبل ما تحفظ. غيّر يوم القياس لو ماكانش النهارده. الكوتش بيشوف قياساتك بس طول ما معاك تدريب شخصي.';

  @override
  String get tourTrendBody =>
      'وزنك اتغير إزاي مع الوقت، والفرق من أول قياس. دوس على الخط تشوف وزنك في يوم معيّن.';

  @override
  String get tourMeasureListBody =>
      'كل قياساتك، مع الفرق عن اللي قبله وأي تعليق من الكوتش. تقدر تمسح القياسات اللي إنت ضفتها.';

  @override
  String get tourDetailsTitle => 'بياناتك';

  @override
  String get tourDetailsSub => 'رقمك وموبايلك وفرعك والكوتش';

  @override
  String get tourDetailsBody =>
      'البيانات المتسجلة ليك في الجيم، زي رقمك وموبايلك وفرعك. لو فيه حاجة غلط، اطلب من الاستقبال يغيّرها.';

  @override
  String get tourPrivacyTitle => 'الخصوصية وتسجيل الخروج';

  @override
  String get tourPrivacySub => 'سياسة الخصوصية والخروج ومسح الحساب';

  @override
  String get tourPrivacyBody => 'اقرا بياناتك بتتستخدم إزاي. بتفتح في المتصفح.';

  @override
  String get tourDeleteBody =>
      'ده بيمسح دخولك للتطبيق نهائي، بعد ما تكتب كلمة السر. الجيم بيحتفظ بسجلات اشتراكك. عشان تستخدم التطبيق تاني، هتحتاج دخول جديد من الجيم.';

  @override
  String get tourSignOutBody =>
      'اخرج من الحساب على الموبايل ده. هتحتاج اسم المستخدم وكلمة السر عشان تدخل تاني.';

  @override
  String get tourLogPrivacyTitle => 'مين يقدر يشوف تمارينك';

  @override
  String get tourLogPrivacyBody =>
      'إنت بس، إلا لو معاك تدريب شخصي. طول ما هو شغال، الكوتش بيشوف التمارين اللي بتسجلها، حتى اللي قبل ما تبدأ معاه.';

  @override
  String get tourCancelScheduleBody =>
      'وتقدر كمان تلغي من الكلاس نفسه في الجدول.';

  @override
  String get newsTitle => 'الأخبار';

  @override
  String get newsAll => 'الكل';

  @override
  String get newsUnread => 'غير المقروءة';

  @override
  String get newsUnreadLabel => 'غير مقروء';

  @override
  String get newsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get newsEmpty => 'لا توجد أخبار بعد. سيُحفظ هنا كل ما يرسله لك الجيم.';

  @override
  String get newsAllCaughtUp => 'لا جديد. قرأت كل شيء.';

  @override
  String get newsLoadFailed => 'تعذّر تحميل الأخبار.';

  @override
  String get newsToday => 'اليوم';

  @override
  String get newsYesterday => 'أمس';

  @override
  String newsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خبرًا غير مقروء',
      few: '$count أخبار غير مقروءة',
      two: 'خبران غير مقروءين',
      one: 'خبر واحد غير مقروء',
    );
    return '$_temp0';
  }

  @override
  String ordersWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبًا بانتظارك',
      few: '$count طلبات بانتظارك',
      two: 'طلبان بانتظارك',
      one: 'طلب واحد بانتظارك',
    );
    return '$_temp0';
  }

  @override
  String get tourNewsSub => 'كل الإشعارات في مكان واحد';

  @override
  String get tourNewsOpenBody =>
      'كل حاجة الجيم بيبعتهالك بتتحفظ هنا، حتى الإشعار اللي فاتك أو اللي قفلته. الرقم بيوضحلك اللي لسه ما قريتوش.';

  @override
  String get tourNewsFilterTitle => 'الكل أو غير المقروءة';

  @override
  String get tourNewsFilterBody => 'اعرض كل حاجة، أو اللي لسه ما قريتوش بس.';

  @override
  String get tourNewsRowTitle => 'خبر واحد';

  @override
  String get tourNewsRowBody =>
      'الأخبار اللي ما اتقرتش مكتوبة بخط تقيل وجنبها نقطة. دوس على أي خبر عشان تقراه ويفتحلك الشاشة المناسبة.';

  @override
  String get tourNewsMarkAllBody => 'علّم كل اللي قدامك إنه اتقرا بدوسة واحدة.';

  @override
  String get tourNotifyNewsBody =>
      'فاتك إشعار؟ كل الإشعارات محفوظة كمان في الأخبار، هنا في الحساب.';

  @override
  String get homeBookClass => 'احجز حصة';

  @override
  String get homeBookClassHint => 'لم تحجز أي حصة بعد. شاهد الحصص المتاحة.';

  @override
  String get tourHomeBookBody =>
      'لسه ما حجزتش كلاس؟ أقرب كلاس تقدر تحجزه بيظهر هنا لو فيه. دوس على الكارت تشوف يومه في الجدول.';

  @override
  String get classDetailsHint => 'عرض تفاصيل الحصة';

  @override
  String get addToCalendar => 'أضف إلى التقويم';

  @override
  String get calendarFailed => 'تعذّر فتح التقويم.';

  @override
  String get restChannelName => 'مؤقت الراحة';

  @override
  String get restNotifTitle => 'وقت الراحة';

  @override
  String get restNotifBody =>
      'تبدأ مجموعتك التالية عندما يصل العداد إلى الصفر.';

  @override
  String get restOverTitle => 'انتهت الراحة';

  @override
  String get restOverBody => 'حان وقت المجموعة التالية.';

  @override
  String get progressTitle => 'تقدمك';

  @override
  String get progressWeekStreak => 'أسابيع ورا بعض';

  @override
  String get progressThisMonth => 'زيارات الشهر ده';

  @override
  String get progressTotal => 'إجمالي الزيارات';

  @override
  String get progressStartStreak => 'تعالى الجيم الأسبوع ده عشان تبدأ سلسلة.';

  @override
  String get progressKeepStreak => 'تعالى مرة على الأقل كل أسبوع عشان تكمّل.';

  @override
  String progressNextBadge(int count, int milestone) {
    return 'فاضل $count لشارة $milestone زيارة';
  }

  @override
  String get progressAllBadges => 'خدت كل الشارات. أسطورة!';

  @override
  String progressBadges(int earned, int all) {
    return 'الشارات: $earned من $all';
  }

  @override
  String get tourHomeProgressBody =>
      'زياراتك الشهر ده وسلسلة أسابيعك. تعالى مرة على الأقل كل أسبوع عشان السلسلة متقطعش. دوس عشان تشوف كل زياراتك وشاراتك.';

  @override
  String get badgesTitle => 'شاراتك';

  @override
  String get tourBadgesBody =>
      'شارات للأسابيع ورا بعض ولعدد زياراتك. كل زيارة بتقربك من الشارة الجاية.';

  @override
  String get progressBadgeVisits => 'زيارة';

  @override
  String get progressBadgeWeeks => 'أسابيع';

  @override
  String progressMonthRing(int count, int goal) {
    return '$count من $goal زيارة الشهر ده';
  }

  @override
  String progressBadgeA11y(int count, String unit, String state) {
    return 'شارة $count $unit، $state';
  }

  @override
  String get progressEarned => 'اتكسبت';

  @override
  String get progressLocked => 'لسه';

  @override
  String get phoneWidgetOff => 'مش متاح في الجيم بتاعك.';

  @override
  String get phoneWidgetWorkout => 'تمرين النهارده';

  @override
  String get phoneWidgetWorkoutStale => 'افتح Forma عشان تشوف تمرين النهارده.';

  @override
  String get phoneWidgetMyQr => 'الكود بتاعي';

  @override
  String get phoneWidgetScan => 'مسح الحصة';

  @override
  String get phoneWidgetRest => 'مفيش تمرين النهارده. ريّح جسمك.';

  @override
  String get shareMonth => 'شارك شهرك';

  @override
  String get shareAction => 'مشاركة';

  @override
  String get shareSeeThrough => 'شفافة';

  @override
  String get shareSave => 'حفظ في الصور';

  @override
  String get shareSaved => 'اتحفظت في صورك. ضيفها فوق الستوري بتاعتك كصورة.';

  @override
  String get shareSaveFailed =>
      'الصورة متحفظتش. اسمح بالوصول للصور من الإعدادات وجرّب تاني.';

  @override
  String get shareGymColours => 'ألوان الجيم';

  @override
  String get shareFailed => 'الصورة متشاركتش. جرّب تاني.';

  @override
  String calendarDaysTrained(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم تمرين',
      few: '$count أيام تمرين',
      two: 'يومين تمرين',
      one: 'يوم تمرين واحد',
      zero: 'مفيش أيام تمرين',
    );
    return '$_temp0، $month';
  }

  @override
  String get tourCalendarTitle => 'شهرك في نظرة';

  @override
  String get tourCalendarBody =>
      'الأيام الملوّنة هي اللي جيت فيها. استخدم الأسهم تشوف شهور قديمة، و«شارك شهرك» عشان تبعت الشهر كصورة باسم الجيم، وتقدر تحط صورتك وراها، أو تحفظ واحدة شفافة تحطها على الستوري.';

  @override
  String get classOnNow => 'شغالة دلوقتي';

  @override
  String classStartsIn(String time) {
    return 'هتبدأ بعد $time';
  }

  @override
  String hoursLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ساعة',
      few: '$hours ساعات',
      two: 'ساعتين',
      one: 'ساعة',
    );
    return '$_temp0';
  }

  @override
  String hoursMinutesLeft(int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ساعة',
      few: '$hours ساعات',
      two: 'ساعتين',
      one: 'ساعة',
    );
    return '$_temp0 و$minutes دقيقة';
  }

  @override
  String recordBefore(String set) {
    return 'قبل كده: $set';
  }

  @override
  String get workoutLoggedCheer => 'اتسجل التمرين. عاش!';

  @override
  String get galleryTitle => 'المعرض';

  @override
  String get gallerySeeAll => 'عرض الكل';

  @override
  String galleryPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صورة',
      few: '$count صور',
      two: 'صورتين',
      one: 'صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String galleryPhotoOf(int index, int count) {
    return 'صورة $index من $count';
  }

  @override
  String get galleryPhotoFailed => 'الصورة دي محملتش.';

  @override
  String get tourHomeGalleryBody =>
      'صور فروع الجيم. دوس على أي واحدة عشان تشوفهم كلهم.';

  @override
  String get healthTitle => 'صحتي';

  @override
  String get healthConnectTitle => 'وصّل ساعتك';

  @override
  String healthPointReads(String hub) {
    return 'فورما بتقرأ خطواتك والسعرات والنوم ونبض القلب والتمارين كل يوم من $hub، ومش بتغيّر فيها حاجة.';
  }

  @override
  String healthPointWatchApp(String hub) {
    return 'من تطبيق ساعتك، زي Samsung Health أو Garmin Connect، شغّل المشاركة مع $hub. ساعة Apple بتعمل ده لوحدها.';
  }

  @override
  String get healthPointPrivate =>
      'إنت بس اللي بتشوف الأرقام دي في التطبيق. الجيم والكوتش مش بيشوفوها.';

  @override
  String get healthPointDelete =>
      'تقدر تلغي التوصيل في أي وقت، وفورما بتمسح الأرقام اللي حفظتها.';

  @override
  String get healthConnectAction => 'توصيل';

  @override
  String get healthInstall => 'تنزيل Health Connect';

  @override
  String get healthNeedsApp =>
      'موبايلك محتاج تطبيق Health Connect من Google Play، أو آخر إصدار منه.';

  @override
  String get healthUnavailable =>
      'الموبايل ده مش بيدعم مشاركة بيانات الصحة مع التطبيقات.';

  @override
  String get healthNotAllowed =>
      'فورما مش مسموح لها تقرأ بيانات صحتك. لو مفيش حاجة فتحت، اسمح لفورما من إعدادات Health Connect على موبايلك.';

  @override
  String get healthAllow => 'سماح';

  @override
  String healthNoData(String hub) {
    return 'مفيش بيانات صحة لسه. اتأكد إن تطبيق ساعتك بيشارك مع $hub، وإن فورما مسموح لها تقرأها.';
  }

  @override
  String get healthToday => 'النهارده';

  @override
  String get healthSteps => 'خطوة';

  @override
  String get healthSleep => 'ساعات النوم';

  @override
  String get healthActiveKcal => 'سعرات النشاط';

  @override
  String get healthHeartRate => 'متوسط النبض';

  @override
  String get healthRestingHeartRate => 'النبض وقت الراحة';

  @override
  String get healthStepsWeek => 'الخطوات في آخر 7 أيام';

  @override
  String get healthNone => 'مفيش بيانات';

  @override
  String get healthWorkouts => 'تمارين من ساعتك';

  @override
  String healthMinutes(int count) {
    return '$count دقيقة';
  }

  @override
  String healthKcal(int count) {
    return '$count سعرة';
  }

  @override
  String healthFrom(String sources) {
    return 'المصدر: $sources';
  }

  @override
  String healthSynced(String time) {
    return 'آخر مزامنة $time';
  }

  @override
  String get healthDisconnect => 'إلغاء التوصيل والمسح';

  @override
  String get healthDisconnectQuestion => 'تلغي توصيل ساعتك؟';

  @override
  String get healthDisconnectBody =>
      'فورما هتمسح أرقام الصحة اللي حفظتها ومش هتقرأ أرقام جديدة على الموبايل ده. ساعتك وتطبيقها هيحتفظوا ببياناتهم.';

  @override
  String get healthDisconnected =>
      'تم إلغاء التوصيل ومسح بيانات صحتك من فورما.';

  @override
  String get healthRun => 'جري';

  @override
  String get healthWalk => 'مشي';

  @override
  String get healthRide => 'عجلة';

  @override
  String get healthSwim => 'سباحة';

  @override
  String get healthStrength => 'تمارين قوة';

  @override
  String get healthYoga => 'يوجا';

  @override
  String get healthWorkout => 'تمرين';

  @override
  String get tourHealthSub => 'الخطوات والنوم والنبض من ساعتك';

  @override
  String get tourHealthBody =>
      'وصّل ساعتك من هنا عشان تشوف خطواتك ونومك ونبضك وتمارينك في التطبيق. إنت بس اللي بتشوفها.';
}
