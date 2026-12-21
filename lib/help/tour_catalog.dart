import '../l10n/l10n.dart';
import '../models/app_config.dart';
import '../models/member_profile.dart';
import '../screens/home_shell.dart' show activitySectionsFor, shellTabsFor;

/// Whether a tour (or one step of it) fits this gym and this person.
typedef TourRule = bool Function(AppConfig config, MemberProfile? profile);
typedef TourText = String Function(AppLocalizations l10n);

bool _always(AppConfig _, MemberProfile? _) => true;

/// One spotlight: the widget registered as [target] (see `TourKeys`), and the
/// screen it lives on.
class TourStep {
  const TourStep({
    required this.target,
    required this.title,
    this.body,
    this.bodyFor,
    this.tab,
    this.alts = const [],
    this.fallbacks = const [],
    this.blockAction = true,
    this.optional = false,
    this.available = _always,
  });

  final String target;

  /// Logical destination (home, shop, schedule, packages, checkins, bookings,
  /// orders, requests, coaching, training, account). Resolved to a shell tab,
  /// or to My activity with an inner tab. Null: app chrome that is always on
  /// screen (bottom bar, app bar), measured without switching tabs.
  final String? tab;

  /// Shown instead, first visible wins, when [target] is not on screen: the
  /// same thing in another layout (flat list vs. category screen) or the
  /// empty state of a list. "Next" runs the action bound to whichever shows.
  final List<String> alts;

  /// Shown only when nothing above turned up after a moment (still loading, or
  /// this person has no such section): the screen's own tab bar, say.
  final List<String> fallbacks;

  /// True: "Next" only explains. False: "Next" (or a tap on the hole) runs the
  /// action the screen bound for [target]. Bound actions only navigate.
  final bool blockAction;

  /// The target depends on data the config can't predict (busyness, PT row):
  /// skipped when it doesn't show up within a moment.
  final bool optional;
  final TourRule available;
  final TourText title;
  final TourText? body;

  /// Text that needs the gym's settings (hold hours, cancel cut-off).
  final String Function(AppLocalizations l10n, AppConfig config)? bodyFor;

  String text(AppLocalizations l10n, AppConfig config) => bodyFor?.call(l10n, config) ?? body!(l10n);
}

enum TourSection { gettingStarted, homeCheckIn, packages, classes, ordersRequests, coaching, training, account }

class TourScenario {
  const TourScenario({
    required this.id,
    required this.section,
    required this.title,
    required this.subtitle,
    required this.steps,
    this.available = _always,
    this.helpTab,
  });

  final String id;
  final TourSection section;
  final TourText title;
  final TourText subtitle;
  final TourRule available;
  final List<TourStep> steps;

  /// Also offered by the `?` of this shell tab (and of its pushed screen), for
  /// tours whose steps live in a screen that is a tab at some gyms only.
  final String? helpTab;

  /// The steps this person sees, or empty when the tour isn't available here.
  List<TourStep> stepsFor(AppConfig config, MemberProfile? profile) {
    if (!available(config, profile)) return const [];
    final out = <TourStep>[];
    for (final s in steps) {
      if (!s.available(config, profile)) continue;
      if (s.tab != null && resolveTab(config, s.tab!) == null) {
        if (s.optional) continue;
        return const []; // A required screen doesn't exist at this gym.
      }
      out.add(s);
    }
    return out.isEmpty || out.every((s) => s.optional) ? const [] : out;
  }

  bool isAvailable(AppConfig config, MemberProfile? profile) => stepsFor(config, profile).isNotEmpty;

  /// Shell tab ids this tour visits, for the `?` button of each tab.
  Set<String> tabsFor(AppConfig config, MemberProfile? profile) {
    final list = stepsFor(config, profile);
    return {
      for (final s in list)
        if (s.tab != null) resolveTab(config, s.tab!)!.$1,
      if (helpTab != null && list.isNotEmpty) helpTab!,
    };
  }
}

/// Where a logical destination lives in this gym's app: the shell tab id and,
/// under My activity, the inner tab. Same rules as a notification tap
/// (`_HomeShellState._onPushOpened`). Null when the gym has no such screen.
(String, String?)? resolveTab(AppConfig config, String dest) {
  final ids = [for (final t in shellTabsFor(config)) t.id];
  if (dest == 'home') return (ids.first, null); // Guests' first tab is Welcome.
  if (ids.contains(dest)) return (dest, null);
  if (ids.contains('activity') && activitySectionsFor(config).contains(dest)) return ('activity', dest);
  return null;
}

/// Tours this person can run, in catalog order.
List<TourScenario> availableScenarios(AppConfig config, MemberProfile? profile) => [
  for (final s in tourCatalog)
    if (s.isAvailable(config, profile)) s,
];

TourScenario? scenarioById(String id) {
  for (final s in tourCatalog) {
    if (s.id == id) return s;
  }
  return null;
}

String sectionLabel(AppLocalizations l, TourSection s) => switch (s) {
  TourSection.gettingStarted => l.tourSecGettingStarted,
  TourSection.homeCheckIn => l.tourSecHome,
  TourSection.packages => l.tourSecPackages,
  TourSection.classes => l.tourSecClasses,
  TourSection.ordersRequests => l.tourSecOrders,
  TourSection.coaching => l.tourSecCoaching,
  TourSection.training => l.tourSecTraining,
  TourSection.account => l.tourSecAccount,
};

bool _member(AppConfig c, MemberProfile? _) => !c.isGuest;
bool _booking(AppConfig c, MemberProfile? _) => c.modules.booking;

/// Shop → (category →) first package. Categories or a flat list, whichever the
/// gym's data gives; an empty shop shows its empty state and the tour ends there.
final _shopSteps = [
  TourStep(
    target: 'shopCategories',
    alts: const ['shopPackage0', 'shopEmpty'],
    tab: 'shop',
    blockAction: false, // Opens "All packages".
    title: (l) => l.tourShopTitle,
    body: (l) => l.tourShopBody,
  ),
  TourStep(
    target: 'categoryPackage0',
    // The category list may still be loading: wait for it (not optional).
    alts: const ['shopPackage0', 'categoryEmpty', 'shopEmpty'],
    blockAction: false, // Opens the package.
    title: (l) => l.tourOpenPackageTitle,
    body: (l) => l.tourOpenPackageBody,
  ),
];

bool _hasTab(AppConfig c, String id) => shellTabsFor(c).any((t) => t.id == id);

/// Coaching: members, and a way in (its own tab, or Home's card, shown only with an active PT).
bool _coaching(AppConfig c, MemberProfile? p) =>
    c.modules.coaching && !c.isGuest && (_hasTab(c, 'coaching') || p?.member.pt != null);

/// My training: members; Home always has its card when there is no tab.
bool _training(AppConfig c, MemberProfile? _) => c.modules.training && !c.isGuest;

/// Open Coaching or My training: the bottom-bar tab when the gym has one, else Home's card
/// (which pushes the screen). "Next" does the opening.
List<TourStep> _openSteps(String tab, String card, TourText title, TourText body) => [
  TourStep(target: 'nav_$tab', blockAction: false, available: (c, _) => _hasTab(c, tab), title: title, body: body),
  TourStep(
    target: card,
    tab: 'home',
    blockAction: false,
    available: (c, _) => !_hasTab(c, tab),
    title: title,
    body: body,
  ),
];

/// One of Coaching's inner tabs, in the shell tab or the pushed screen. "Done" opens it.
TourStep _coachingTab(String id, TourText title, TourText body) =>
    TourStep(target: 'coachingTab_$id', alts: ['coachingScreen_$id'], blockAction: false, title: title, body: body);

/// A section inside one of Coaching's inner tabs, else [alt], else the tab bar.
TourStep _coachingPart(String id, TourText title, TourText body, {String? alt}) => TourStep(
  target: 'coachingTab_$id',
  alts: ['coachingScreen_$id', if (alt != null) ...['coachingTab_$alt', 'coachingScreen_$alt']],
  fallbacks: const ['coachingTab_tabs', 'coachingScreen_tabs'],
  title: title,
  body: body,
);

/// Parts of My coach that need an active PT package.
bool _coachingPt(AppConfig c, MemberProfile? p) => _coaching(c, p) && p?.member.pt != null;

TourStep _trainingStep(String id, TourText title, TourText body, {bool optional = false}) =>
    TourStep(target: 'trainingTab_$id', alts: ['trainingScreen_$id'], optional: optional, title: title, body: body);

/// Schedule's branch filter, shown when classes run at more than one branch.
final _branchesStep = TourStep(
  target: 'scheduleBranches',
  tab: 'schedule',
  optional: true,
  title: (l) => l.tourBranchesTitle,
  body: (l) => l.tourBranchesBody,
);

/// A bottom-bar destination step, shown only when the gym has that tab.
TourStep _navStep(String id, TourText title, TourText body) =>
    TourStep(target: 'nav_$id', title: title, body: body, available: (c, _) => shellTabsFor(c).any((t) => t.id == id));

/// Every tour. Tours for later build phases are added here as their screens get keys.
final List<TourScenario> tourCatalog = [
  TourScenario(
    id: 'app-overview',
    section: TourSection.gettingStarted,
    title: (l) => l.tourOverviewTitle,
    subtitle: (l) => l.tourOverviewSub,
    steps: [
      _navStep('welcome', (l) => l.tabWelcome, (l) => l.tourNavWelcome),
      _navStep('home', (l) => l.tabHome, (l) => l.tourNavHome),
      _navStep('coaching', (l) => l.coachingTab, (l) => l.tourNavCoaching),
      _navStep('shop', (l) => l.tabShop, (l) => l.tourNavShop),
      _navStep('schedule', (l) => l.tabSchedule, (l) => l.tourNavSchedule),
      _navStep('activity', (l) => l.tabActivity, (l) => l.tourNavActivity),
      _navStep('packages', (l) => l.tabPackages, (l) => l.tourNavPackages),
      _navStep('checkins', (l) => l.tabCheckIns, (l) => l.tourNavCheckIns),
      _navStep('training', (l) => l.trainingTab, (l) => l.tourNavTraining),
      _navStep('account', (l) => l.tabAccount, (l) => l.tourNavAccount),
      TourStep(target: 'shellHelp', title: (l) => l.tourHelpButtonTitle, body: (l) => l.tourHelpButtonBody),
    ],
  ),
  TourScenario(
    id: 'guest-welcome',
    section: TourSection.gettingStarted,
    title: (l) => l.tabWelcome,
    subtitle: (l) => l.tourGuestSub,
    available: (c, _) => c.isGuest,
    steps: [
      TourStep(
        target: 'guestWelcome',
        tab: 'home',
        title: (l) => l.tabWelcome,
        bodyFor: (l, c) => c.modules.catalog ? l.tourGuestShopBody : l.tourGuestBody,
      ),
      TourStep(
        target: 'guestWays',
        tab: 'home',
        title: (l) => l.tourGuestWaysTitle,
        bodyFor: (l, c) => [
          l.tourGuestWaysBody,
          if (c.contactWhatsapp != null) l.tourGuestWhatsappBody,
          if (resolveTab(c, 'schedule') != null) l.tourGuestScheduleBody,
        ].join(' '),
      ),
    ],
  ),
  TourScenario(
    id: 'contact-gym',
    section: TourSection.gettingStarted,
    title: (l) => l.tourContactTitle,
    subtitle: (l) => l.tourContactSub,
    available: (c, _) => c.contactWhatsapp != null,
    steps: [
      TourStep(
        target: 'shopReception',
        tab: 'shop',
        title: (l) => l.tourContactTitle,
        body: (l) => l.tourContactBody,
      ),
    ],
  ),
  TourScenario(
    id: 'notifications',
    section: TourSection.gettingStarted,
    title: (l) => l.tourNotifyTitle,
    subtitle: (l) => l.tourNotifySub,
    steps: [
      TourStep(
        target: 'accountLanguage',
        tab: 'account',
        title: (l) => l.tourNotifyTitle,
        body: (l) => l.tourNotifyBody,
      ),
      TourStep(target: 'accountNews', tab: 'account', title: (l) => l.newsTitle, body: (l) => l.tourNotifyNewsBody),
    ],
  ),
  TourScenario(
    id: 'news',
    section: TourSection.gettingStarted,
    title: (l) => l.newsTitle,
    subtitle: (l) => l.tourNewsSub,
    helpTab: 'news',
    steps: [
      TourStep(
        target: 'accountNews',
        tab: 'account',
        blockAction: false,
        title: (l) => l.newsTitle,
        body: (l) => l.tourNewsOpenBody,
      ),
      TourStep(target: 'newsFilter', title: (l) => l.tourNewsFilterTitle, body: (l) => l.tourNewsFilterBody),
      TourStep(
        target: 'newsRow0',
        alts: const ['newsEmpty'],
        title: (l) => l.tourNewsRowTitle,
        body: (l) => l.tourNewsRowBody,
      ),
      TourStep(
        target: 'newsMarkAll',
        optional: true,
        title: (l) => l.newsMarkAllRead,
        body: (l) => l.tourNewsMarkAllBody,
      ),
    ],
  ),
  TourScenario(
    id: 'show-qr',
    section: TourSection.homeCheckIn,
    title: (l) => l.tourQrTitle,
    subtitle: (l) => l.tourQrSub,
    available: _member,
    steps: [
      TourStep(
        target: 'homePass',
        tab: 'home',
        title: (l) => l.tourQrTitle,
        body: (l) => l.tourQrBody,
      ),
      TourStep(
        target: 'homePass',
        tab: 'home',
        title: (l) => l.tourCardTitle,
        body: (l) => l.tourCardBody,
      ),
    ],
  ),
  TourScenario(
    id: 'class-scan',
    section: TourSection.homeCheckIn,
    title: (l) => l.classScanButton,
    subtitle: (l) => l.tourScanSub,
    available: _member, // Same rule as the button on Home.
    steps: [TourStep(target: 'homeScan', tab: 'home', title: (l) => l.classScanButton, body: (l) => l.tourScanBody)],
  ),
  TourScenario(
    id: 'home-today',
    section: TourSection.homeCheckIn,
    title: (l) => l.tourHomeTitle,
    subtitle: (l) => l.tourHomeSub,
    available: _member,
    steps: [
      TourStep(
        target: 'homePackage',
        tab: 'home',
        title: (l) => l.tourHomePackageTitle,
        body: (l) => l.tourHomePackageBody,
      ),
      TourStep(
        target: 'homeNextClass',
        tab: 'home',
        optional: true,
        title: (l) => l.nextClass,
        body: (l) => l.tourHomeNextClassBody,
      ),
      TourStep(
        target: 'homeBookClass',
        tab: 'home',
        optional: true,
        title: (l) => l.homeBookClass,
        body: (l) => l.tourHomeBookBody,
      ),
      // Shown only when the gym turned busyness on, the member has a class booked, or has PT.
      TourStep(
        target: 'homeBusy',
        tab: 'home',
        optional: true,
        title: (l) => l.gymBusynessTitle,
        body: (l) => l.tourHomeBusyBody,
      ),
      TourStep(
        target: 'homeProgress',
        tab: 'home',
        optional: true,
        title: (l) => l.progressTitle,
        body: (l) => l.tourHomeProgressBody,
      ),
      TourStep(
        target: 'homePt',
        tab: 'home',
        optional: true,
        title: (l) => l.personalTraining,
        body: (l) => l.tourHomePtBody,
      ),
      TourStep(
        target: 'homeGallery',
        tab: 'home',
        optional: true,
        title: (l) => l.galleryTitle,
        body: (l) => l.tourHomeGalleryBody,
      ),
    ],
  ),
  TourScenario(
    id: 'browse-packages',
    section: TourSection.packages,
    title: (l) => l.tourBrowseTitle,
    subtitle: (l) => l.tourBrowseSub,
    available: (c, _) => c.modules.catalog && !c.canOrderPackages,
    steps: [
      ..._shopSteps,
      TourStep(
        target: 'detailPrice',
        alts: const ['detailTitle'],
        optional: true,
        title: (l) => l.tourDetailTitle,
        body: (l) => l.tourDetailReceptionBody,
      ),
    ],
  ),
  TourScenario(
    id: 'buy-package',
    section: TourSection.packages,
    title: (l) => l.tourBuyTitle,
    subtitle: (l) => l.tourBuySub,
    available: (c, _) => c.canOrderPackages,
    steps: [
      ..._shopSteps,
      TourStep(
        target: 'detailPrice',
        alts: const ['detailTitle'],
        optional: true,
        title: (l) => l.tourDetailTitle,
        body: (l) => l.tourDetailBody,
      ),
      TourStep(
        target: 'detailPay',
        optional: true,
        available: (c, _) => c.packagePaymentModes.length > 1,
        title: (l) => l.howToPay,
        body: (l) => l.tourPayChooseBody,
      ),
      // One step per way this gym takes payment, on its option row; Buy itself is never pressed.
      TourStep(
        target: 'detailPay_online',
        alts: const ['detailBuy'], // One way to pay: no choice list, the button says it.
        optional: true,
        available: (c, _) => c.canPayOnline,
        title: (l) => l.tourPayCardTitle,
        body: (l) => l.tourPayCardBody,
      ),
      TourStep(
        target: 'detailPay_instapay',
        alts: const ['detailBuy'], // One way to pay: no choice list, the button says it.
        optional: true,
        available: (c, _) => c.canPayInstapay,
        title: (l) => l.tourPayInstapayTitle,
        bodyFor: (l, c) => l.tourPayInstapayBody(c.instapay!.proofWithinHours),
      ),
      TourStep(
        target: 'detailPay_at_gym',
        alts: const ['detailBuy'], // One way to pay: no choice list, the button says it.
        optional: true,
        available: (c, _) => c.canPayAtGym,
        title: (l) => l.tourPayAtGymTitle,
        bodyFor: (l, c) => l.tourPayAtGymBody(c.holdHours),
      ),
    ],
  ),
  TourScenario(
    id: 'my-packages',
    section: TourSection.packages,
    title: (l) => l.tourMyPackagesTitle,
    subtitle: (l) => l.tourMyPackagesSub,
    available: _member,
    steps: [
      TourStep(
        target: 'packagesFirst',
        alts: const ['packagesEmpty'],
        tab: 'packages',
        title: (l) => l.tourMyPackagesTitle,
        body: (l) => l.tourMyPackagesBody,
      ),
    ],
  ),
  TourScenario(
    id: 'my-checkins',
    section: TourSection.packages,
    title: (l) => l.tourCheckInsTitle,
    subtitle: (l) => l.tourCheckInsSub,
    available: _member,
    steps: [
      TourStep(
        target: 'checkinsFirst',
        alts: const ['checkinsEmpty'],
        tab: 'checkins',
        title: (l) => l.tourCheckInsTitle,
        body: (l) => l.tourCheckInsBody,
      ),
      TourStep(
        target: 'checkinsCalendar',
        tab: 'checkins',
        optional: true,
        title: (l) => l.tourCalendarTitle,
        body: (l) => l.tourCalendarBody,
      ),
      TourStep(
        target: 'checkinsBadges',
        tab: 'checkins',
        optional: true,
        title: (l) => l.badgesTitle,
        body: (l) => l.tourBadgesBody,
      ),
    ],
  ),
  TourScenario(
    id: 'book-class',
    section: TourSection.classes,
    title: (l) => l.tourBookTitle,
    subtitle: (l) => l.tourBookSub,
    available: _booking, // Schedule tab: catalog + a gym type with classes (resolved from the shell).
    steps: [
      _branchesStep,
      TourStep(
        target: 'scheduleDays',
        alts: const ['scheduleEmpty'],
        tab: 'schedule',
        title: (l) => l.tourDaysTitle,
        body: (l) => l.tourDaysBody,
      ),
      TourStep(
        target: 'scheduleSlot0',
        alts: const ['scheduleDayEmpty', 'scheduleEmpty'],
        tab: 'schedule',
        title: (l) => l.tourBookTitle,
        bodyFor: (l, c) =>
            '${l.tourBookBody(c.bookingWindowDays, c.maxActiveBookings)} ${l.cancelUntil(c.cancelCutoffHours)}',
      ),
    ],
  ),
  TourScenario(
    id: 'see-schedule',
    section: TourSection.classes,
    title: (l) => l.tourSeeScheduleTitle,
    subtitle: (l) => l.tourSeeScheduleSub,
    available: (c, _) => !c.modules.booking,
    steps: [
      _branchesStep,
      TourStep(
        target: 'scheduleDays',
        alts: const ['scheduleEmpty'],
        tab: 'schedule',
        title: (l) => l.tourDaysTitle,
        body: (l) => l.tourDaysBody,
      ),
      TourStep(
        target: 'scheduleSlot0',
        alts: const ['scheduleDayEmpty', 'scheduleEmpty'],
        tab: 'schedule',
        title: (l) => l.tourSeeScheduleTitle,
        body: (l) => l.tourSeeScheduleBody,
      ),
    ],
  ),
  TourScenario(
    id: 'waitlist',
    section: TourSection.classes,
    title: (l) => l.tourWaitlistTitle,
    subtitle: (l) => l.tourWaitlistSub,
    available: _booking,
    steps: [
      TourStep(
        target: 'scheduleFull0',
        alts: const ['scheduleSlot0', 'scheduleDayEmpty', 'scheduleEmpty'],
        tab: 'schedule',
        title: (l) => l.tourWaitlistTitle,
        body: (l) => l.tourWaitlistBody,
      ),
    ],
  ),
  TourScenario(
    id: 'drop-in',
    section: TourSection.classes,
    title: (l) => l.tourDropInTitle,
    subtitle: (l) => l.tourDropInSub,
    available: (c, _) => c.modules.booking && c.hasDropIns && c.dropInPaymentModes.isNotEmpty,
    steps: [
      // Prices in Shop, when the gym lists any (built lazily at the end of the list).
      TourStep(
        target: 'shopDropIns',
        tab: 'shop',
        optional: true,
        title: (l) => l.dropInsTitle,
        body: (l) => l.tourDropInPricesBody,
      ),
      TourStep(
        target: 'scheduleDropIn0',
        alts: const ['scheduleSlot0', 'scheduleDayEmpty', 'scheduleEmpty'],
        tab: 'schedule',
        title: (l) => l.tourDropInTitle,
        bodyFor: (l, c) => [
          l.tourDropInBody,
          if (c.dropInPaymentModes.contains('online')) l.tourDropInCard,
          if (c.dropInPaymentModes.contains('at_gym')) l.tourDropInAtGym,
        ].join(' '),
      ),
    ],
  ),
  TourScenario(
    id: 'my-bookings',
    section: TourSection.classes,
    title: (l) => l.tourMyBookingsTitle,
    subtitle: (l) => l.tourMyBookingsSub,
    available: _booking,
    steps: [
      TourStep(
        target: 'bookingsFirst',
        alts: const ['bookingsPastFirst', 'bookingsEmpty'],
        tab: 'bookings',
        title: (l) => l.tourMyBookingsTitle,
        body: (l) => l.tourMyBookingsBody,
      ),
      TourStep(
        target: 'bookingsFirst',
        alts: const ['bookingsPastFirst', 'bookingsEmpty'],
        tab: 'bookings',
        title: (l) => l.cancelBooking,
        bodyFor: (l, c) => [
          l.cancelUntil(c.cancelCutoffHours),
          l.tourCancelBody,
          if (resolveTab(c, 'schedule') != null) l.tourCancelScheduleBody,
        ].join(' '),
      ),
      TourStep(
        target: 'bookingsFirst',
        alts: const ['bookingsPastFirst', 'bookingsEmpty'],
        tab: 'bookings',
        available: (c, _) => c.hasDropIns && c.canPayOnline,
        title: (l) => l.payNow,
        body: (l) => l.tourBookingPayBody,
      ),
    ],
  ),
  TourScenario(
    id: 'track-order',
    section: TourSection.ordersRequests,
    title: (l) => l.tourOrdersTitle,
    subtitle: (l) => l.tourOrdersSub,
    available: (c, _) => c.modules.purchases,
    steps: [
      TourStep(
        target: 'ordersFirst',
        alts: const ['ordersEmpty'],
        tab: 'orders',
        title: (l) => l.tourOrdersTitle,
        body: (l) => l.tourOrdersBody,
      ),
      TourStep(
        target: 'ordersFirst',
        alts: const ['ordersEmpty'],
        tab: 'orders',
        title: (l) => l.payNow,
        body: (l) => l.tourOrdersPayBody,
      ),
      TourStep(
        target: 'ordersFirst',
        alts: const ['ordersEmpty'],
        tab: 'orders',
        available: (c, _) => c.canPayInstapay,
        title: (l) => l.payByInstapay,
        body: (l) => l.tourOrdersInstapayBody,
      ),
      TourStep(
        target: 'ordersFirst',
        alts: const ['ordersEmpty'],
        tab: 'orders',
        title: (l) => l.cancelOrder,
        body: (l) => l.tourOrdersCancelBody,
      ),
    ],
  ),
  TourScenario(
    id: 'freeze-request',
    section: TourSection.ordersRequests,
    title: (l) => l.askFreeze,
    subtitle: (l) => l.tourFreezeSub,
    available: _member, // Requests is a members-only tab (resolved from the shell).
    steps: [
      TourStep(target: 'requestFreeze', tab: 'requests', title: (l) => l.askFreeze, body: (l) => l.tourFreezeBody),
    ],
  ),
  TourScenario(
    id: 'pt-request',
    section: TourSection.ordersRequests,
    title: (l) => l.askPt,
    subtitle: (l) => l.tourPtRequestSub,
    available: _member,
    steps: [TourStep(target: 'requestPt', tab: 'requests', title: (l) => l.askPt, body: (l) => l.tourPtRequestBody)],
  ),
  TourScenario(
    id: 'my-requests',
    section: TourSection.ordersRequests,
    title: (l) => l.tourRequestsTitle,
    subtitle: (l) => l.tourRequestsSub,
    available: _member,
    steps: [
      TourStep(
        target: 'requestsFirst',
        alts: const ['requestsEmpty'],
        tab: 'requests',
        title: (l) => l.tourRequestsTitle,
        body: (l) => l.tourRequestsBody,
      ),
    ],
  ),
  TourScenario(
    id: 'coaching-today',
    section: TourSection.coaching,
    title: (l) => l.tourCoachTodayTitle,
    subtitle: (l) => l.tourCoachTodaySub,
    available: _coaching,
    helpTab: 'coaching',
    steps: [
      ..._openSteps('coaching', 'homeCoaching', (l) => l.coachingTab, (l) => l.tourOpenCoachingBody),
      _coachingTab('today', (l) => l.coachingToday, (l) => l.tourCoachTodayBody),
    ],
  ),
  TourScenario(
    id: 'log-plan-workout',
    section: TourSection.coaching,
    title: (l) => l.tourSetsTitle,
    subtitle: (l) => l.tourSetsSub,
    available: _coaching,
    helpTab: 'coaching',
    steps: [
      ..._openSteps('coaching', 'homeCoaching', (l) => l.coachingTab, (l) => l.tourOpenCoachingBody),
      _coachingTab('today', (l) => l.coachingToday, (l) => l.tourCoachTodayBody),
      _coachingPart('exercise', (l) => l.tourSetsTitle, (l) => l.tourSetsBody, alt: 'rest'),
      _coachingPart('exercise', (l) => l.coachingRestTimer, (l) => l.tourRestBody, alt: 'rest'),
      _coachingPart('days', (l) => l.tourDaysBackTitle, (l) => l.tourDaysBackBody),
    ],
  ),
  TourScenario(
    id: 'exercise-how-to',
    section: TourSection.coaching,
    title: (l) => l.tourHowToTitle,
    subtitle: (l) => l.tourHowToSub,
    available: _coaching,
    helpTab: 'coaching',
    steps: [
      ..._openSteps('coaching', 'homeCoaching', (l) => l.coachingTab, (l) => l.tourOpenCoachingBody),
      _coachingTab('today', (l) => l.coachingToday, (l) => l.tourCoachTodayBody),
      _coachingPart('exercise', (l) => l.tourHowToTitle, (l) => l.tourHowToBody, alt: 'rest'),
    ],
  ),
  TourScenario(
    id: 'log-meals',
    section: TourSection.coaching,
    title: (l) => l.tourMealsTitle,
    subtitle: (l) => l.tourMealsSub,
    available: _coaching,
    helpTab: 'coaching',
    steps: [
      ..._openSteps('coaching', 'homeCoaching', (l) => l.coachingTab, (l) => l.tourOpenCoachingBody),
      _coachingTab('today', (l) => l.coachingToday, (l) => l.tourCoachTodayBody),
      _coachingPart('rings', (l) => l.tourRingsTitle, (l) => l.tourRingsBody),
      _coachingPart('meal', (l) => l.tourMealsTitle, (l) => l.tourMealsBody),
    ],
  ),
  TourScenario(
    id: 'coaching-plan',
    section: TourSection.coaching,
    title: (l) => l.tourCoachPlanTitle,
    subtitle: (l) => l.tourCoachPlanSub,
    available: _coaching,
    helpTab: 'coaching',
    steps: [
      ..._openSteps('coaching', 'homeCoaching', (l) => l.coachingTab, (l) => l.tourOpenCoachingBody),
      _coachingTab('plan', (l) => l.coachingMyPlan, (l) => l.tourCoachPlanBody),
    ],
  ),
  TourScenario(
    id: 'my-coach',
    section: TourSection.coaching,
    title: (l) => l.coachMyCoachTab,
    subtitle: (l) => l.tourMyCoachSub,
    available: _coaching,
    helpTab: 'coaching',
    steps: [
      ..._openSteps('coaching', 'homeCoaching', (l) => l.coachingTab, (l) => l.tourOpenCoachingBody),
      _coachingTab('coach', (l) => l.coachMyCoachTab, (l) => l.tourMyCoachBody),
      _coachingPart('notes', (l) => l.coachNotesTitle, (l) => l.tourNotesBody),
      TourStep(
        target: 'coachingTab_renew',
        alts: const ['coachingScreen_renew'],
        optional: true,
        title: (l) => l.tourRenewTitle,
        body: (l) => l.tourRenewBody,
      ),
    ],
  ),
  TourScenario(
    id: 'pt-booking',
    section: TourSection.coaching,
    title: (l) => l.tourPtBookTitle,
    subtitle: (l) => l.tourPtBookSub,
    available: _coachingPt,
    helpTab: 'coaching',
    steps: [
      ..._openSteps('coaching', 'homeCoaching', (l) => l.coachingTab, (l) => l.tourOpenCoachingBody),
      _coachingTab('coach', (l) => l.coachMyCoachTab, (l) => l.tourOpenMyCoachBody),
      _coachingPart('booking', (l) => l.tourPtBookTitle, (l) => l.tourPtBookBody),
    ],
  ),
  TourScenario(
    id: 'weekly-check-in',
    section: TourSection.coaching,
    title: (l) => l.tourWeeklyTitle,
    subtitle: (l) => l.tourWeeklySub,
    available: _coachingPt,
    helpTab: 'coaching',
    steps: [
      ..._openSteps('coaching', 'homeCoaching', (l) => l.coachingTab, (l) => l.tourOpenCoachingBody),
      _coachingTab('coach', (l) => l.coachMyCoachTab, (l) => l.tourOpenMyCoachBody),
      _coachingPart('checkIn', (l) => l.tourWeeklyTitle, (l) => l.tourWeeklyBody),
    ],
  ),
  TourScenario(
    id: 'form-clips',
    section: TourSection.coaching,
    title: (l) => l.tourClipsTitle,
    subtitle: (l) => l.tourClipsSub,
    available: _coachingPt,
    helpTab: 'coaching',
    steps: [
      ..._openSteps('coaching', 'homeCoaching', (l) => l.coachingTab, (l) => l.tourOpenCoachingBody),
      _coachingTab('coach', (l) => l.coachMyCoachTab, (l) => l.tourOpenMyCoachBody),
      _coachingPart('clips', (l) => l.tourClipsTitle, (l) => l.tourClipsBody),
    ],
  ),
  TourScenario(
    id: 'monthly-report',
    section: TourSection.coaching,
    title: (l) => l.reportTitle,
    subtitle: (l) => l.reportSubtitle,
    available: _coachingPt,
    helpTab: 'coaching',
    steps: [
      ..._openSteps('coaching', 'homeCoaching', (l) => l.coachingTab, (l) => l.tourOpenCoachingBody),
      _coachingTab('coach', (l) => l.coachMyCoachTab, (l) => l.tourOpenMyCoachBody),
      _coachingPart('report', (l) => l.reportTitle, (l) => l.tourReportBody),
    ],
  ),
  TourScenario(
    id: 'log-workout',
    section: TourSection.training,
    title: (l) => l.trainingLogWorkout,
    subtitle: (l) => l.tourLogSub,
    available: _training,
    helpTab: 'training',
    steps: [
      ..._openSteps('training', 'homeTraining', (l) => l.trainingTab, (l) => l.tourOpenTrainingBody),
      _trainingStep('log', (l) => l.trainingLogWorkout, (l) => l.tourLogBody),
      _trainingStep('log', (l) => l.tourLogTipsTitle, (l) => l.tourLogTipsBody),
      _trainingStep('log', (l) => l.tourLogPrivacyTitle, (l) => l.tourLogPrivacyBody),
    ],
  ),
  TourScenario(
    id: 'training-progress',
    section: TourSection.training,
    title: (l) => l.tourTrainProgTitle,
    subtitle: (l) => l.tourTrainProgSub,
    available: _training,
    helpTab: 'training',
    steps: [
      ..._openSteps('training', 'homeTraining', (l) => l.trainingTab, (l) => l.tourOpenTrainingBody),
      _trainingStep('score', (l) => l.trainingWeekStreak, (l) => l.tourStreakBody, optional: true),
      _trainingStep('tips', (l) => l.trainingTips, (l) => l.tourTipsBody, optional: true),
      _trainingStep('records', (l) => l.trainingRecords, (l) => l.tourRecordsBody, optional: true),
      _trainingStep('workouts', (l) => l.trainingMyWorkouts, (l) => l.tourWorkoutsBody),
    ],
  ),
  TourScenario(
    id: 'pt-preview',
    section: TourSection.training,
    title: (l) => l.tourPtPreviewTitle,
    subtitle: (l) => l.tourPtPreviewSub,
    available: (c, p) => _training(c, p) && c.training.ptPreview,
    helpTab: 'training',
    steps: [
      ..._openSteps('training', 'homeTraining', (l) => l.trainingTab, (l) => l.tourOpenTrainingBody),
      _trainingStep('pt', (l) => l.personalTraining, (l) => l.tourPtPreviewBody),
    ],
  ),
  TourScenario(
    id: 'my-progress',
    section: TourSection.training,
    title: (l) => l.myProgress,
    subtitle: (l) => l.tourProgressSub,
    // Same rule as the row in Account.
    available: (c, _) => !c.isGuest && (c.modules.coaching || (c.modules.training && c.training.measurements)),
    steps: [
      TourStep(
        target: 'accountProgress',
        tab: 'account',
        blockAction: false,
        title: (l) => l.myProgress,
        body: (l) => l.tourProgressBody,
      ),
      TourStep(
        target: 'progressHistory',
        optional: true,
        available: (c, _) => c.modules.coaching,
        title: (l) => l.coachingLast30Days,
        body: (l) => l.tourHistoryBody,
      ),
      TourStep(
        target: 'progressAdd',
        alts: const ['progressEmpty'],
        title: (l) => l.coachingAddMeasurement,
        body: (l) => l.tourAddMeasureBody,
      ),
      TourStep(
        target: 'progressTrend',
        optional: true,
        title: (l) => l.coachingWeightTrend,
        body: (l) => l.tourTrendBody,
      ),
      TourStep(
        target: 'progressList',
        optional: true,
        title: (l) => l.coachingMeasurements,
        body: (l) => l.tourMeasureListBody,
      ),
    ],
  ),
  TourScenario(
    id: 'my-health',
    section: TourSection.training,
    title: (l) => l.healthTitle,
    subtitle: (l) => l.tourHealthSub,
    // Same rule as the row in Account.
    available: (c, _) => !c.isGuest && c.health,
    helpTab: 'health',
    steps: [
      TourStep(
        target: 'accountHealth',
        tab: 'account',
        title: (l) => l.healthTitle,
        body: (l) => l.tourHealthBody,
      ),
    ],
  ),
  TourScenario(
    id: 'your-details',
    section: TourSection.account,
    title: (l) => l.tourDetailsTitle,
    subtitle: (l) => l.tourDetailsSub,
    steps: [
      TourStep(
        target: 'accountDetails',
        alts: const ['accountPhoto'],
        tab: 'account',
        title: (l) => l.tourDetailsTitle,
        body: (l) => l.tourDetailsBody,
      ),
    ],
  ),
  TourScenario(
    id: 'profile-photo',
    section: TourSection.account,
    title: (l) => l.tourPhotoTitle,
    subtitle: (l) => l.tourPhotoSub,
    steps: [
      TourStep(target: 'accountPhoto', tab: 'account', title: (l) => l.tourPhotoTitle, body: (l) => l.tourPhotoBody),
    ],
  ),
  TourScenario(
    id: 'language-appearance',
    section: TourSection.account,
    title: (l) => l.tourLangTitle,
    subtitle: (l) => l.tourLangSub,
    steps: [
      TourStep(target: 'accountLanguage', tab: 'account', title: (l) => l.language, body: (l) => l.tourLangBody),
      TourStep(
        target: 'accountAppearance',
        tab: 'account',
        title: (l) => l.appearance,
        body: (l) => l.tourAppearanceBody,
      ),
    ],
  ),
  TourScenario(
    id: 'change-password',
    section: TourSection.account,
    title: (l) => l.changePassword,
    subtitle: (l) => l.tourPasswordSub,
    steps: [
      TourStep(
        target: 'accountPassword',
        tab: 'account',
        title: (l) => l.changePassword,
        body: (l) => l.tourPasswordBody,
      ),
    ],
  ),
  TourScenario(
    id: 'privacy-sign-out',
    section: TourSection.account,
    title: (l) => l.tourPrivacyTitle,
    subtitle: (l) => l.tourPrivacySub,
    steps: [
      TourStep(
        target: 'accountPrivacy',
        tab: 'account',
        title: (l) => l.privacyPolicy,
        body: (l) => l.tourPrivacyBody,
      ),
      TourStep(
        target: 'accountDelete',
        tab: 'account',
        title: (l) => l.deleteAccount,
        body: (l) => l.tourDeleteBody,
      ),
      TourStep(
        target: 'accountSignOut',
        tab: 'account',
        title: (l) => l.signOut,
        body: (l) => l.tourSignOutBody,
      ),
    ],
  ),
];
