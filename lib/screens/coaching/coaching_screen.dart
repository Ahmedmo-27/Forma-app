import 'package:flutter/material.dart';

import '../../core/coaching_api.dart';
import '../../help/help_page.dart';
import '../../help/tour_controller.dart';
import '../../l10n/l10n.dart';
import '../../models/member_profile.dart';
import '../../state/session_controller.dart';
import '../../state/session_scope.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../home_shell.dart';
import 'plan_overview_view.dart';
import 'coach_view.dart';
import 'today_view.dart';

/// The coaching API for the signed-in member, wired to the session so a signed-out or switched-off answer is
/// handled the same way as on every other screen.
CoachingApi coachingApiFor(SessionController session) {
  // The username is saved at sign-in, so the key is right even on an offline launch before /me answers.
  final memberKey = session.lastUsername ?? session.profile?.member.id ?? 'anon';
  final modules = session.appConfig.modules;
  return CoachingApi(
    transport: ApiCoachingTransport(session.api),
    store: CoachingStore(memberKey),
    onApiError: session.handleApiError,
    onToday: (today) {
      // Not an answer for someone who has signed out since.
      if (memberKey == (session.lastUsername ?? session.profile?.member.id ?? 'anon')) session.showWorkoutOnPhone(today);
    },
    plansOn: modules.coaching,
    trainingOn: modules.training,
  );
}

/// "60", "62.5": numbers without a pointless ".0".
String fmtNum(num? v, {int places = 1}) {
  if (v == null) return '–';
  if (v == v.roundToDouble()) return v.toInt().toString();
  return v.toStringAsFixed(places).replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Short weekday name for 0 = Sunday … 6 = Saturday, in the app language.
String weekdayName(BuildContext context, int weekday) =>
    AppDates.weekdayShort(context, DateTime(2026, 12, 6 + weekday));

/// Today / My plan, as a tab of the shell or inside [CoachingScreen]. Progress lives on the profile page (`ProgressScreen`).
class CoachingHome extends StatefulWidget {
  const CoachingHome({super.key, this.api, this.initialTab = 0, this.tourPrefix = 'coachingTab'});

  /// For tests; built from the session otherwise.
  final CoachingApi? api;

  /// 0 Today, 1 My plan.
  final int initialTab;

  /// Tour key prefix: the shell tab and a pushed [CoachingScreen] can be mounted at once.
  final String tourPrefix;

  @override
  State<CoachingHome> createState() => _CoachingHomeState();
}

class _CoachingHomeState extends State<CoachingHome> with SingleTickerProviderStateMixin {
  CoachingApi? _api;
  late final TabController _tabs = TabController(length: 3, vsync: this, initialIndex: widget.initialTab.clamp(0, 2));
  late final _tourActions = {
    for (final (i, id) in const ['today', 'plan', 'coach'].indexed)
      '${widget.tourPrefix}_$id': () => _tabs.animateTo(i),
  };

  @override
  void initState() {
    super.initState();
    for (final MapEntry(:key, :value) in _tourActions.entries) {
      TourController.instance.bind(key, value);
    }
  }

  @override
  void dispose() {
    for (final MapEntry(:key, :value) in _tourActions.entries) {
      TourController.instance.unbind(key, value);
    }
    _tabs.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _api ??= widget.api ?? coachingApiFor(SessionScope.read(context));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final api = _api!;
    final p = widget.tourPrefix;
    return Column(
      children: [
        TabBar(
          key: TourKeys.of('${p}_tabs'),
          controller: _tabs,
          tabs: [
            Tab(key: TourKeys.of('${p}_today'), text: l10n.coachingToday),
            Tab(key: TourKeys.of('${p}_plan'), text: l10n.coachingMyPlan),
            Tab(key: TourKeys.of('${p}_coach'), text: l10n.coachMyCoachTab),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              TodayView(api: api, tourPrefix: p),
              PlanOverviewView(api: api),
              CoachView(api: api, tourPrefix: p),
            ],
          ),
        ),
      ],
    );
  }
}

/// [CoachingHome] as its own page, opened from Home when the bottom bar has no room for a Coaching tab.
class CoachingScreen extends StatelessWidget {
  const CoachingScreen({super.key, this.api, this.initialTab = 0});

  final CoachingApi? api;
  final int initialTab;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.coachingTab),
      actions: const [HelpButton(tab: 'coaching')],
    ),
    body: PageWidth(child: CoachingHome(api: api, initialTab: initialTab, tourPrefix: 'coachingScreen')),
  );
}

/// Home's way in: goes to the Coaching tab when the shell has one, otherwise opens [CoachingScreen].
class CoachingEntryCard extends StatelessWidget {
  const CoachingEntryCard({super.key, this.pt});

  /// The personal-training balance, shown under the plan.
  final PtSummary? pt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    void open() {
      final shell = ShellNavigator.maybeOf(context);
      if (shell != null && shell.has('coaching')) {
        shell.select('coaching');
      } else {
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CoachingScreen()));
      }
    }

    return SurfaceCard(
      onTap: open,
      child: Row(
        children: [
          Container(
            width: AppSpace.targetMin,
            height: AppSpace.targetMin,
            decoration: BoxDecoration(color: r.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Icon(Icons.fitness_center, color: r.onPrimaryContainer),
          ),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.coachingHomeCardTitle, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                Text(l10n.coachingHomeCardBody, style: text.bodySmall?.copyWith(color: r.muted)),
                if (pt case final pt?) ...[
                  const SizedBox(height: AppSpace.s4),
                  Text(
                    key: TourKeys.of('homePt'),
                    [
                      l10n.personalTraining,
                      l10n.sessionsLeftOf(pt.left, pt.total),
                      if (pt.expiresAt != null) l10n.expiresOn(AppDates.date(context, pt.expiresAt!)),
                    ].join(' · '),
                    style: text.bodySmall?.copyWith(color: r.ink, fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
          Semantics(
            label: l10n.coachingOpenPlan,
            child: Icon(Icons.chevron_right, color: r.muted),
          ),
        ],
      ),
    );
  }
}
