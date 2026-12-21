import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../core/push_service.dart';
import '../help/help_page.dart';
import '../help/tour_controller.dart';
import '../models/app_config.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../ui/ui.dart';
import '../widgets/card_choice_sheet.dart';
import 'account_tab.dart';
import 'attendance_tab.dart';
import 'class_scan_screen.dart';
import 'coaching/coaching_screen.dart';
import 'coaching/progress_view.dart';
import 'guest_home_tab.dart';
import 'home_tab.dart';
import 'my_actions_tabs.dart';
import 'packages_tab.dart';
import 'schedule_tab.dart';
import 'shop_tab.dart';
import 'training/pt_preview_screen.dart';
import 'training/training_screen.dart';

/// One bottom-bar tab.
class ShellTab {
  const ShellTab({
    required this.id,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.builder,
  });

  final String id;
  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations l10n) label;
  final WidgetBuilder builder;
}

/// Tabs for this person at this gym, in order (at most five, for the bottom bar).
///
/// Members: Home, Packages, Check-ins, Account. Guests (no member ID yet):
/// Welcome, Account. With the catalog module on, Shop and Schedule follow Home
/// (Schedule only when the gym has classes). When any app module is on, members
/// get Packages, Check-ins and their bookings / orders / requests together
/// under My activity; guests get My activity for bookings and orders.
List<ShellTab> shellTabsFor(AppConfig config) {
  final m = config.modules;
  final catalog = m.catalog;
  final activity = activitySectionsFor(config);
  final grouped = config.isGuest ? activity.isNotEmpty : (catalog || activity.length > 2);
  final home = config.isGuest
      ? ShellTab(
          id: 'welcome',
          icon: Icons.waving_hand_outlined,
          selectedIcon: Icons.waving_hand,
          label: (l) => l.tabWelcome,
          builder: (_) => const GuestHomeTab(),
        )
      : ShellTab(
          id: 'home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          label: (l) => l.tabHome,
          builder: (_) => const HomeTab(),
        );
  final tabs = [
    home,
    if (catalog)
      ShellTab(
        id: 'shop',
        icon: Icons.storefront_outlined,
        selectedIcon: Icons.storefront,
        label: (l) => l.tabShop,
        builder: (_) => const ShopTab(),
      ),
    if (catalog && config.hasSchedule)
      ShellTab(
        id: 'schedule',
        icon: Icons.calendar_month_outlined,
        selectedIcon: Icons.calendar_month,
        label: (l) => l.tabSchedule,
        builder: (_) => const ScheduleTab(),
      ),
    if (grouped)
      ShellTab(
        id: 'activity',
        icon: Icons.card_membership_outlined,
        selectedIcon: Icons.card_membership,
        label: (l) => l.tabActivity,
        builder: (_) => const ActivityTab(),
      ),
    if (!config.isGuest && !grouped) ...[
      ShellTab(
        id: 'packages',
        icon: Icons.card_membership_outlined,
        selectedIcon: Icons.card_membership,
        label: (l) => l.tabPackages,
        builder: (_) => const PackagesTab(),
      ),
      ShellTab(
        id: 'checkins',
        icon: Icons.history,
        selectedIcon: Icons.history,
        label: (l) => l.tabCheckIns,
        builder: (_) => const AttendanceTab(),
      ),
    ],
    ShellTab(
      id: 'account',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      label: (l) => l.tabAccount,
      builder: (_) => const AccountTab(),
    ),
  ];
  // Coaching (members only) gets a tab after Home when the bar has room; Home always links to it too.
  if (m.coaching && !config.isGuest && tabs.length < 5) {
    tabs.insert(
      1,
      ShellTab(
        id: 'coaching',
        icon: Icons.fitness_center,
        selectedIcon: Icons.fitness_center,
        label: (l) => l.coachingTab,
        builder: (_) => const CoachingHome(),
      ),
    );
  }
  // My training (members only) sits beside Account on the same terms.
  if (m.training && !config.isGuest && tabs.length < 5) {
    tabs.insert(
      tabs.length - 1,
      ShellTab(
        id: 'training',
        icon: Icons.insights_outlined,
        selectedIcon: Icons.insights,
        label: (l) => l.trainingTab,
        builder: (_) => const TrainingHome(),
      ),
    );
  }
  return tabs;
}

/// The inner tabs of My activity, by id: packages, checkins (members), then
/// bookings, orders, requests (requests for members only) as the gym turns them on.
List<String> activitySectionsFor(AppConfig config) {
  final m = config.modules;
  return [
    if (!config.isGuest) ...['packages', 'checkins'],
    if (m.booking) 'bookings',
    if (m.purchases) 'orders',
    if (m.requests && !config.isGuest) 'requests',
  ];
}

/// Whether a notification or News item for [section] opens something for this person at this gym.
bool canOpenSection(AppConfig config, String section) {
  final m = config.modules;
  switch (section) {
    case PushService.cardChoiceSection || 'qr' || 'scan':
      return !config.isGuest;
    case 'coaching' || 'coach' || 'workout':
      return m.coaching && !config.isGuest;
    case 'training':
      return m.training && !config.isGuest;
    case 'home':
      return true;
  }
  final ids = [for (final t in shellTabsFor(config)) t.id];
  return ids.contains(section) || (ids.contains('activity') && activitySectionsFor(config).contains(section));
}

/// The member's packages, check-ins, bookings, orders and requests under one tab.
class ActivityTab extends StatelessWidget {
  const ActivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = activitySectionsFor(SessionScope.of(context).appConfig);
    final focus = ShellNavigator.maybeOf(context)?.activityFocus;
    if (focus == null) return _build(context, sections, null);
    // A notification tap picks the inner tab; the new key rebuilds it with fresh data.
    return ValueListenableBuilder<String?>(
      valueListenable: focus,
      builder: (context, section, _) => _build(context, sections, section),
    );
  }

  Widget _build(BuildContext context, List<String> sections, String? focus) {
    final l10n = context.l10n;
    String label(String id) => switch (id) {
      'packages' => l10n.tabPackages,
      'checkins' => l10n.tabCheckIns,
      'bookings' => l10n.tabBookings,
      'orders' => l10n.tabOrders,
      _ => l10n.tabRequests,
    };
    Widget view(String id) => switch (id) {
      'packages' => const PackagesTab(),
      'checkins' => const AttendanceTab(),
      'bookings' => const MyBookingsView(),
      'orders' => const MyOrdersView(),
      _ => const MyRequestsView(),
    };
    final initial = focus == null ? 0 : sections.indexOf(focus).clamp(0, sections.length - 1);
    return DefaultTabController(
      key: ValueKey('${sections.join(',')}|$focus'),
      initialIndex: initial,
      length: sections.length,
      child: Column(
        children: [
          TabBar(
            isScrollable: sections.length > 3,
            tabAlignment: sections.length > 3 ? TabAlignment.start : null,
            tabs: [
              for (final id in sections)
                id == 'orders' ? Tab(child: _OrdersTabLabel(label(id))) : Tab(text: label(id)),
            ],
          ),
          Expanded(child: TabBarView(children: [for (final id in sections) view(id)])),
        ],
      ),
    );
  }
}

/// "Orders" with the number of orders waiting for the member's payment or screenshot.
class _OrdersTabLabel extends StatelessWidget {
  const _OrdersTabLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SessionScope.of(context).ordersWaiting,
    builder: (context, n, _) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        if (n > 0) ...[
          const SizedBox(width: AppSpace.s8),
          Semantics(
            label: context.l10n.ordersWaitingCount(n),
            excludeSemantics: true,
            child: Badge(label: Text(badgeCount(n))),
          ),
        ],
      ],
    ),
  );
}

/// "9+" above nine, as badges show it.
String badgeCount(int n) => n > 9 ? '9+' : '$n';

/// Signed-in shell: app bar with the gym's logo and name, the dark ink bottom bar, tabs from the app config.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  String _current = 'home';
  bool _cardPromptOpen = false;
  bool _cardPromptChecked = false;
  bool _tourOfferChecked = false;
  final _navActions = <String, VoidCallback>{};
  final _activityFocus = ValueNotifier<String?>(null);
  final _scheduleDay = ValueNotifier<DateTime?>(null);
  PushService? _push;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    TourController.instance
      ..attach(SessionScope.of(context))
      ..selectTab = _openTab
      ..currentTab = _currentTabId
      ..bind('accountProgress', _tourOpenProgress)
      ..bind('accountNews', _tourOpenNews);
    final push = SessionScope.of(context).push;
    if (identical(push, _push)) return;
    _push?.opened.removeListener(_onPushOpened);
    _push = push..opened.addListener(_onPushOpened);
    // A tap that launched the app arrived before this screen existed.
    WidgetsBinding.instance.addPostFrameCallback((_) => _onPushOpened());
    if (!_cardPromptChecked) {
      _cardPromptChecked = true;
      WidgetsBinding.instance.addObserver(this);
      // A card tap may be waiting for an answer from before the app opened.
      WidgetsBinding.instance.addPostFrameCallback((_) => _promptCardChoice());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _promptCardChoice();
  }

  /// Ask about a waiting card tap, once at a time.
  Future<void> _promptCardChoice() async {
    if (_cardPromptOpen || !mounted) return;
    _cardPromptOpen = true;
    try {
      await promptPendingCardChoice(context);
    } finally {
      _cardPromptOpen = false;
    }
    _offerFirstTour();
  }

  /// The shell tab on screen (falls back to the first, as [build] does).
  String _currentTabId() {
    final ids = [for (final t in shellTabsFor(SessionScope.read(context).appConfig)) t.id];
    return ids.contains(_current) ? _current : ids.first;
  }

  /// Opens [tab], on the inner tab [section] of My activity when given.
  void _openTab(String tab, String? section) {
    if (!mounted) return;
    setState(() => _current = tab);
    if (section != null) _focusActivity(section);
  }

  // Tour action: the My progress row of Account.
  void _tourOpenProgress() =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProgressScreen()));

  // Tour action: the News row of Account.
  void _tourOpenNews() => openNews(context);

  /// Show a My activity inner tab, even if it was picked before and the member
  /// swiped away since (a ValueNotifier ignores the same value twice).
  void _focusActivity(String section) {
    if (_activityFocus.value != section) {
      _activityFocus.value = section;
      return;
    }
    _activityFocus.value = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _activityFocus.value = section;
    });
  }

  /// Once per account, after the real config has arrived: offer the overview.
  /// Never while the card-choice sheet is up (it calls this when it closes).
  Future<void> _offerFirstTour() async {
    if (_tourOfferChecked || _cardPromptOpen || !mounted) return;
    final session = SessionScope.read(context);
    // The fallback config would show four tabs and mark the offer used.
    if (session.profile == null || identical(session.appConfig, AppConfig.fallback) || session.lastUsername == null) {
      return;
    }
    _tourOfferChecked = true;
    final tours = TourController.instance;
    if (tours.active || !await tours.claimFirstRunOffer() || !mounted) return;
    final l10n = context.l10n;
    final start = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.tourOfferTitle, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: AppSpace.s8),
              Text(l10n.tourOfferBody, style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: AppSpace.s16),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.tourOfferStart)),
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.tourOfferLater)),
            ],
          ),
        ),
      ),
    );
    if (start == true && mounted) tours.start('app-overview');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _push?.opened.removeListener(_onPushOpened);
    _activityFocus.dispose();
    _scheduleDay.dispose();
    final tours = TourController.instance
      ..unbind('accountProgress', _tourOpenProgress)
      ..unbind('accountNews', _tourOpenNews);
    for (final MapEntry(:key, :value) in _navActions.entries) {
      tours.unbind('nav_$key', value);
    }
    if (tours.selectTab == _openTab) {
      tours
        ..stop()
        ..selectTab = null
        ..currentTab = null;
    }
    super.dispose();
  }

  /// A notification was tapped: go to its tab (or My activity's inner tab).
  void _onPushOpened() {
    final section = _push?.opened.value;
    if (section == null || !mounted) return;
    _push!.opened.value = null;
    final config = SessionScope.of(context).appConfig;
    if (!canOpenSection(config, section)) return;
    final ids = [for (final t in shellTabsFor(config)) t.id];
    // A card tap with more than one option: ask what it was for.
    if (section == PushService.cardChoiceSection) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      _promptCardChoice();
      return;
    }
    // A coaching plan was published or updated: open it fresh on the plan tab.
    if (section == 'coaching') {
      Navigator.of(context)
        ..popUntil((route) => route.isFirst)
        ..push(MaterialPageRoute<void>(builder: (_) => const CoachingScreen(initialTab: 1)));
      return;
    }
    // The quick buttons on the phone's home screen, and the QR button on the iPhone's Lock Screen.
    if (section == 'qr' || section == 'scan') {
      Navigator.of(context).popUntil((route) => route.isFirst);
      final member = SessionScope.read(context).profile?.member;
      if (section == 'scan') {
        scanClassQr(context);
      } else if (member?.checkInCode != null) {
        openFullScreenQr(context, member!);
      }
      return;
    }
    // The Today's workout widget on the phone's home screen.
    if (section == 'workout') {
      Navigator.of(context)
        ..popUntil((route) => route.isFirst)
        ..push(MaterialPageRoute<void>(builder: (_) => const CoachingScreen()));
      return;
    }
    // The coach left a note on a plan workout: open My coach.
    if (section == 'coach') {
      Navigator.of(context)
        ..popUntil((route) => route.isFirst)
        ..push(MaterialPageRoute<void>(builder: (_) => const CoachingScreen(initialTab: 2)));
      return;
    }
    // An answer to "I'm interested in PT".
    if (section == 'training') {
      Navigator.of(context)
        ..popUntil((route) => route.isFirst)
        ..push(
          MaterialPageRoute<void>(
            builder: (_) => config.training.ptPreview ? const PtPreviewScreen() : const TrainingScreen(),
          ),
        );
      return;
    }
    String? target;
    if (section == 'home') {
      // Guests' first tab is Welcome; a gym notification "opens Home" lands there.
      target = ids.first;
    } else if (ids.contains(section)) {
      target = section;
    } else if (ids.contains('activity') && activitySectionsFor(config).contains(section)) {
      target = 'activity';
      _focusActivity(section);
    }
    if (target == null) return;
    // Close any screen on top (package detail, payment) so the tab is visible.
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() => _current = target!);
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final gym = session.gym;
    final l10n = context.l10n;
    final tabs = shellTabsFor(session.appConfig);

    // Tabs can change under us (the gym switched something off): fall back to the first.
    var index = tabs.indexWhere((t) => t.id == _current);
    if (index < 0) index = 0;
    final gymName = gym?.name.isNotEmpty == true ? gym!.name : 'Forma';
    // Tour actions: "Next" on a bottom-bar step opens that tab (coaching and training tours).
    final tours = TourController.instance;
    for (final tab in tabs) {
      tours.bind(
        'nav_${tab.id}',
        _navActions.putIfAbsent(
          tab.id,
          () =>
              () => _openTab(tab.id, null),
        ),
      );
    }
    // Profile or config may arrive after the first frame; the offer waits for both.
    if (!_tourOfferChecked) WidgetsBinding.instance.addPostFrameCallback((_) => _offerFirstTour());

    return Scaffold(
      appBar: AppBar(
        // Start-aligned gym logo + name on Home, the tab name elsewhere (theme: bg + hairline).
        titleSpacing: AppSpace.gutter,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: GymLogo(name: gymName, url: gym?.logoUrl, size: 32),
            ),
            const SizedBox(width: AppSpace.s12),
            Flexible(
              child: FadeOnChange(
                value: tabs[index].id,
                child: Text(index == 0 ? gymName : tabs[index].label(l10n), overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
        ),
        // The only keyed HelpButton: pushed screens add their own, without a key.
        actions: [HelpButton(key: TourKeys.of('shellHelp'), tab: tabs[index].id)],
      ),
      body: PageWidth(child: ShellNavigator(
        tabIds: [for (final t in tabs) t.id],
        activityFocus: _activityFocus,
        scheduleDay: _scheduleDay,
        // An inner tab of My activity (check-ins) opens through it.
        select: (id) => tabs.any((t) => t.id == id) ? setState(() => _current = id) : _openTab('activity', id),
        child: FadeOnChange(
          value: tabs[index].id,
          child: IndexedStack(
            index: index,
            children: [for (final tab in tabs) KeyedSubtree(key: ValueKey(tab.id), child: tab.builder(context))],
          ),
        ),
      )),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          if (i != index) AppHaptics.tick();
          setState(() => _current = tabs[i].id);
        },
        destinations: [
          for (final tab in tabs)
            NavigationDestination(
              key: TourKeys.of('nav_${tab.id}'),
              icon: tab.id == 'account' ? _NewsBadge(Icon(tab.icon)) : Icon(tab.icon),
              selectedIcon: tab.id == 'account' ? _NewsBadge(Icon(tab.selectedIcon)) : Icon(tab.selectedIcon),
              label: tab.label(l10n),
            ),
        ],
      ),
    );
  }
}

/// The Account icon with the unread News count, so a member on another tab sees something is new.
class _NewsBadge extends StatelessWidget {
  const _NewsBadge(this.icon);
  final Widget icon;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SessionScope.of(context).newsUnread,
    builder: (context, n, _) => n == 0
        ? icon
        : Semantics(
            label: context.l10n.newsUnreadCount(n),
            child: Badge(label: Text(badgeCount(n)), child: icon),
          ),
  );
}

/// Lets a tab send the member to another tab (e.g. guest Welcome → Shop).
class ShellNavigator extends InheritedWidget {
  const ShellNavigator({
    super.key,
    required this.tabIds,
    required this.select,
    this.activityFocus,
    this.scheduleDay,
    required super.child,
  });

  /// The day Schedule should show next (Home's next class); Schedule listens and ignores null.
  final ValueNotifier<DateTime?>? scheduleDay;

  /// Opens Schedule on [day].
  void showScheduleDay(DateTime day) {
    if (!has('schedule')) return;
    // Null first, so the same day picked twice still lands after the member moved away.
    scheduleDay?.value = null;
    scheduleDay?.value = DateTime(day.year, day.month, day.day);
    select('schedule');
  }

  /// The My activity inner tab to show, set when a notification is tapped.
  final ValueListenable<String?>? activityFocus;

  /// The shell's tabs, in order.
  final List<String> tabIds;
  final ValueChanged<String> select;

  bool has(String id) => tabIds.contains(id);

  static ShellNavigator? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ShellNavigator>();

  @override
  bool updateShouldNotify(ShellNavigator old) => old.tabIds.join(',') != tabIds.join(',');
}
