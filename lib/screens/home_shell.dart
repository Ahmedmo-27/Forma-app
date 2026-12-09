import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/app_config.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../ui/gym_logo.dart';
import 'account_tab.dart';
import 'attendance_tab.dart';
import 'guest_home_tab.dart';
import 'home_tab.dart';
import 'my_actions_tabs.dart';
import 'packages_tab.dart';
import 'schedule_tab.dart';
import 'shop_tab.dart';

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
  return [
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

/// The member's packages, check-ins, bookings, orders and requests under one tab.
class ActivityTab extends StatelessWidget {
  const ActivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sections = activitySectionsFor(SessionScope.of(context).appConfig);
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
    return DefaultTabController(
      key: ValueKey(sections.join(',')),
      length: sections.length,
      child: Column(
        children: [
          TabBar(
            isScrollable: sections.length > 3,
            tabAlignment: sections.length > 3 ? TabAlignment.start : null,
            tabs: [for (final id in sections) Tab(text: label(id))],
          ),
          Expanded(child: TabBarView(children: [for (final id in sections) view(id)])),
        ],
      ),
    );
  }
}

/// Signed-in shell: app bar with the gym's logo and name, the dark ink bottom bar, tabs from the app config.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  String _current = 'home';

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

    return Scaffold(
      appBar: AppBar(
        // Start-aligned gym logo + name on Home, the tab name elsewhere (theme: bg + hairline).
        titleSpacing: AppSpace.gutter,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: GymLogo(name: gymName, url: gym?.logoUrl, size: 32)),
            const SizedBox(width: AppSpace.s12),
            Flexible(
              child: Text(index == 0 ? gymName : tabs[index].label(l10n), overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      body: ShellNavigator(
        tabIds: [for (final t in tabs) t.id],
        select: (id) => setState(() => _current = id),
        child: IndexedStack(
          index: index,
          children: [for (final tab in tabs) KeyedSubtree(key: ValueKey(tab.id), child: tab.builder(context))],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => _current = tabs[i].id),
        destinations: [
          for (final tab in tabs)
            NavigationDestination(icon: Icon(tab.icon), selectedIcon: Icon(tab.selectedIcon), label: tab.label(l10n)),
        ],
      ),
    );
  }
}

/// Lets a tab send the member to another tab (e.g. guest Welcome → Shop).
class ShellNavigator extends InheritedWidget {
  const ShellNavigator({super.key, required this.tabIds, required this.select, required super.child});

  /// The shell's tabs, in order.
  final List<String> tabIds;
  final ValueChanged<String> select;

  bool has(String id) => tabIds.contains(id);

  static ShellNavigator? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ShellNavigator>();

  @override
  bool updateShouldNotify(ShellNavigator old) => old.tabIds.join(',') != tabIds.join(',');
}
