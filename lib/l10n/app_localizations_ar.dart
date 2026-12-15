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
  String get bookingIncluded => 'مشمولة في باقتك. اعرض كود الدخول عند وصولك.';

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
  String get paidClassCancelHint =>
      'تم الدفع بالبطاقة. للإلغاء تواصل مع الجيم.';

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
      'يُحذف الآن: اسم الدخول وكلمة المرور، والهواتف المسجّلة لاستقبال الإشعارات.';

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
  String get peakNowChip => 'ذروة';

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
}
