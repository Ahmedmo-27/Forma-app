/// What this gym's app shows the signed-in person.
///
/// Comes from the backend (`appConfig` in /member-portal/login and /me, also
/// GET /member-portal/config). The server has already combined what Forma
/// granted the gym with what the gym owner switched on, and it enforces the
/// same rules on every request; the app only uses this to pick tabs and buttons.
class AppConfig {
  const AppConfig({
    this.viewer = Viewer.member,
    this.modules = const AppModules(),
    this.training = const TrainingParts(),
    this.paymentModes = const [],
    this.guestsEnabled = false,
    this.showPrices = true,
    this.contactWhatsapp,
    this.hasSchedule = true,
    this.hasDropIns = true,
    this.bookingWindowDays = 7,
    this.cancelCutoffHours = 2,
    this.maxActiveBookings = 3,
    this.holdHours = 48,
    this.instapay,
    this.onlineProvider,
    this.gallery = false,
    this.health = false,
    this.progress = true,
    this.classOffer = true,
  });

  /// Before the first answer from the server: a member with nothing extra.
  static const fallback = AppConfig();

  final Viewer viewer;
  final AppModules modules;

  /// What the gym left on inside My training (with `modules.training`).
  final TrainingParts training;

  /// "at_gym", "instapay", "online". Empty until a payment mode is set up.
  final List<String> paymentModes;
  final bool guestsEnabled;
  final bool showPrices;

  /// Gym's WhatsApp number for the "Message the gym" button, or null.
  final String? contactWhatsapp;

  /// The gym type has a class schedule / drop-ins, so the catalog can skip empty screens.
  final bool hasSchedule;
  final bool hasDropIns;
  final int bookingWindowDays;
  final int cancelCutoffHours;
  final int maxActiveBookings;

  /// How long reception holds a package ordered "pay at the gym".
  final int holdHours;

  /// Where to send an InstaPay transfer; null unless the gym takes InstaPay.
  final InstapayDetails? instapay;

  /// The gym's card payment provider ("paymob"); null unless card payments are on.
  final String? onlineProvider;

  /// The gym shows branch photos (the Gallery) on Home.
  final bool gallery;

  /// The server has My health (watch data). Off on older servers.
  final bool health;

  /// The gym shows the "Your progress" card (streak, month ring, badges) on Home.
  final bool progress;

  /// Home offers the next class to book to a member with nothing booked.
  final bool classOffer;

  bool get isGuest => viewer == Viewer.guest;

  /// The person can order in the app and pay at reception.
  bool get canPayAtGym => modules.purchases && paymentModes.contains('at_gym');

  /// The person can transfer by InstaPay and send the screenshot in the app.
  bool get canPayInstapay => modules.purchases && paymentModes.contains('instapay') && instapay != null;

  /// The person can pay by card in the app, on the gym's own payment page.
  bool get canPayOnline => modules.purchases && paymentModes.contains('online') && onlineProvider != null;

  /// Ways to pay for a package, in the order the app offers them.
  List<String> get packagePaymentModes => [
        if (canPayOnline) 'online',
        if (canPayInstapay) 'instapay',
        if (canPayAtGym) 'at_gym',
      ];

  /// Ways to pay for a class drop-in (InstaPay is for packages only).
  List<String> get dropInPaymentModes => [
        if (canPayOnline) 'online',
        if (canPayAtGym) 'at_gym',
      ];

  /// Packages can be ordered in the app at all.
  bool get canOrderPackages => packagePaymentModes.isNotEmpty;

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    final catalog = json['catalog'] is Map<String, dynamic> ? json['catalog'] as Map<String, dynamic> : const {};
    final booking = json['booking'] is Map<String, dynamic> ? json['booking'] as Map<String, dynamic> : const {};
    final atGym = json['atGym'] is Map<String, dynamic> ? json['atGym'] as Map<String, dynamic> : const {};
    final whatsapp = catalog['contactWhatsapp']?.toString().trim();
    return AppConfig(
      viewer: json['viewer'] == 'guest' ? Viewer.guest : Viewer.member,
      modules: AppModules.fromJson(json['modules'] is Map<String, dynamic> ? json['modules'] : const {}),
      training: TrainingParts.fromJson(json['training'] is Map<String, dynamic> ? json['training'] : const {}),
      paymentModes: (json['paymentModes'] as List? ?? const []).whereType<String>().toList(),
      guestsEnabled: json['guestsEnabled'] == true,
      showPrices: catalog['showPrices'] != false,
      contactWhatsapp: whatsapp == null || whatsapp.isEmpty ? null : whatsapp,
      hasSchedule: catalog['hasSchedule'] != false,
      hasDropIns: catalog['hasDropIns'] != false,
      bookingWindowDays: _int(booking['windowDays']) ?? 7,
      cancelCutoffHours: _int(booking['cancelCutoffHours']) ?? 2,
      maxActiveBookings: _int(booking['maxActiveBookings']) ?? 3,
      holdHours: _int(atGym['holdHours']) ?? 48,
      instapay: json['instapay'] is Map<String, dynamic> ? InstapayDetails.fromJson(json['instapay']) : null,
      onlineProvider: json['online'] is Map<String, dynamic> ? _provider(json['online']['provider']) : null,
      gallery: json['gallery'] == true,
      health: json['health'] == true,
      // Older servers send no flag: on.
      progress: json['progress'] != false,
      classOffer: json['classOffer'] != false,
    );
  }

  Map<String, dynamic> toJson() => {
        'viewer': viewer == Viewer.guest ? 'guest' : 'member',
        'modules': modules.toJson(),
        'training': training.toJson(),
        'paymentModes': paymentModes,
        'guestsEnabled': guestsEnabled,
        'catalog': {
          'showPrices': showPrices,
          'contactWhatsapp': contactWhatsapp,
          'hasSchedule': hasSchedule,
          'hasDropIns': hasDropIns,
        },
        'booking': {
          'windowDays': bookingWindowDays,
          'cancelCutoffHours': cancelCutoffHours,
          'maxActiveBookings': maxActiveBookings,
        },
        'atGym': {'holdHours': holdHours},
        'instapay': instapay?.toJson(),
        'online': onlineProvider == null ? null : {'provider': onlineProvider},
        'gallery': gallery,
        'health': health,
        'progress': progress,
        'classOffer': classOffer,
      };
}

/// Card providers this app knows how to open. An unknown one hides card payment.
const _knownProviders = {'paymob'};
String? _provider(dynamic v) => _knownProviders.contains(v) ? v as String : null;

enum Viewer { member, guest }

/// The gym's InstaPay details, as the owner typed them.
class InstapayDetails {
  const InstapayDetails({this.ipa, this.mobile, this.accountName, this.paymentLink, this.instructions, this.proofWithinHours = 24});

  /// InstaPay address, e.g. "mygym@instapay".
  final String? ipa;
  final String? mobile;
  final String? accountName;

  /// https link that opens InstaPay with the gym filled in.
  final String? paymentLink;
  final String? instructions;
  final int proofWithinHours;

  factory InstapayDetails.fromJson(Map<String, dynamic> json) {
    String? text(String key) {
      final v = json[key]?.toString().trim();
      return v == null || v.isEmpty ? null : v;
    }

    final link = text('paymentLink');
    return InstapayDetails(
      ipa: text('ipa'),
      mobile: text('mobile'),
      accountName: text('accountName'),
      paymentLink: link != null && link.startsWith('https://') ? link : null,
      instructions: text('instructions'),
      proofWithinHours: _int(json['proofWithinHours']) ?? 24,
    );
  }

  Map<String, dynamic> toJson() => {
        'ipa': ipa,
        'mobile': mobile,
        'accountName': accountName,
        'paymentLink': paymentLink,
        'instructions': instructions,
        'proofWithinHours': proofWithinHours,
      };
}

class AppModules {
  const AppModules({this.catalog = false, this.booking = false, this.purchases = false, this.requests = false, this.coaching = false, this.training = false});

  final bool catalog;
  final bool booking;
  final bool purchases;
  final bool requests;

  /// Workout and nutrition plans from the member's coach, and InBody progress (members only).
  final bool coaching;

  /// My training: workouts the member logs on their own (members only).
  final bool training;

  factory AppModules.fromJson(Map<String, dynamic> json) => AppModules(
        catalog: json['catalog'] == true,
        booking: json['booking'] == true,
        purchases: json['purchases'] == true,
        requests: json['requests'] == true,
        coaching: json['coaching'] == true,
        training: json['training'] == true,
      );

  Map<String, dynamic> toJson() =>
      {'catalog': catalog, 'booking': booking, 'purchases': purchases, 'requests': requests, 'coaching': coaching, 'training': training};
}

/// The parts of My training the gym owner can switch off one by one.
class TrainingParts {
  const TrainingParts({this.measurements = false, this.ptPreview = false});

  final bool measurements;

  /// Coach profiles, the sample plan and "I'm interested in PT".
  final bool ptPreview;

  // Records and tips need no switch here: the server leaves them out of its answer.
  factory TrainingParts.fromJson(Map<String, dynamic> json) =>
      TrainingParts(measurements: json['measurements'] == true, ptPreview: json['ptPreview'] == true);

  Map<String, dynamic> toJson() => {'measurements': measurements, 'ptPreview': ptPreview};
}

int? _int(dynamic value) => value == null ? null : (value is num ? value.toInt() : int.tryParse('$value'));
