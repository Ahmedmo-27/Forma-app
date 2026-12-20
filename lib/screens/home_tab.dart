import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/screen_awake.dart';
import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../models/member_actions.dart';
import '../models/member_profile.dart';
import '../models/occupancy.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import '../widgets/action_feedback.dart';
import '../widgets/gym_busyness_card.dart';
import '../widgets/reload_on_show.dart';
import 'class_scan_screen.dart';
import 'coaching/coaching_screen.dart';
import 'home_shell.dart';
import 'training/training_screen.dart';

/// Home offers Renew from this many days or sessions left.
const _renewDays = 7;
const _renewSessions = 2;

/// Greeting, the brand block (current package scoreboard + check-in pass),
/// how busy the gym is, the next booked class and the PT balance.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with ReloadOnShow {
  String? _error;
  MyBooking? _nextClass;

  /// The bookings answered at least once, so "Book a class" never flashes while they load.
  bool _nextClassKnown = false;
  GymOccupancy? _occupancy;
  String? _occupancyBranch;
  Timer? _occupancyTimer;
  bool? _wasFailing;

  @override
  Future<void> reload() => Future.wait([_loadNextClass(), _loadOccupancy()]);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The session retries on its own after a network failure; when it gets
    // through, reload the rows that failed with it.
    final failing = SessionScope.of(context).profileRefreshFailed;
    if (_wasFailing == true && !failing) {
      _error = null;
      reload();
    }
    _wasFailing = failing;
    // Busyness changes through the day; keep it fresh while Home is the tab on screen.
    if (Visibility.of(context)) {
      _occupancyTimer ??= Timer.periodic(const Duration(minutes: 2), (_) => _loadOccupancy());
    } else {
      _occupancyTimer?.cancel();
      _occupancyTimer = null;
    }
  }

  @override
  void initState() {
    super.initState();
    TourController.instance
      ..bind('homeCoaching', _tourOpenCoaching)
      ..bind('homeTraining', _tourOpenTraining);
  }

  @override
  void dispose() {
    TourController.instance
      ..unbind('homeCoaching', _tourOpenCoaching)
      ..unbind('homeTraining', _tourOpenTraining);
    _occupancyTimer?.cancel();
    super.dispose();
  }

  // Tour actions: the pushed screens, for gyms whose bottom bar has no room for these tabs.
  void _tourOpenCoaching() =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CoachingScreen()));
  void _tourOpenTraining() =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TrainingScreen()));

  /// How busy the gym is. A gym that has not switched it on lists no branches,
  /// which hides the card; a failed refresh keeps the last answer.
  Future<void> _loadOccupancy() async {
    try {
      final data = await SessionScope.read(context).occupancy();
      if (mounted) setState(() => _occupancy = data);
    } catch (_) {}
  }

  bool get _bookingOn {
    final config = SessionScope.read(context).appConfig;
    return config.modules.booking && !config.isGuest;
  }

  /// The next class the member is booked into. A failed refresh keeps the last answer.
  Future<void> _loadNextClass() async {
    if (!_bookingOn) {
      if (_nextClass != null) setState(() => _nextClass = null);
      return;
    }
    try {
      final bookings = await SessionScope.read(context).myBookings();
      final upcoming = bookings.upcoming.where((b) => b.isActive && b.endAt.isAfter(clock.now())).toList()
        ..sort((a, b) => a.startAt.compareTo(b.startAt));
      if (mounted) {
        setState(() {
          _nextClass = upcoming.isEmpty ? null : upcoming.first;
          _nextClassKnown = true;
        });
      }
    } catch (_) {}
  }

  Future<void> _scan() async {
    await scanClassQr(context);
    if (mounted) reload();
  }

  /// The way to the Shop when the member needs a package now; null when they don't, or the gym has no Shop.
  String? _shopLabel(MemberProfile profile) {
    if (!(ShellNavigator.maybeOf(context)?.has('shop') ?? false) || profile.member.blocked) return null;
    // The next package is already there.
    if (profile.subscriptions.any((s) => s.status == SubscriptionStatus.upcoming)) return null;
    final sub = profile.currentSubscription;
    if (sub == null) return context.l10n.guestBrowsePackages;
    if (sub.status == SubscriptionStatus.upcoming || profile.member.freeze != null) return null;
    final fewDays = (sub.daysLeft ?? _renewDays + 1) <= _renewDays;
    final fewSessions = (sub.sessionLimit ?? 0) > 0 && (sub.sessionsLeft ?? _renewSessions + 1) <= _renewSessions;
    return fewDays || fewSessions ? context.l10n.homeRenew : null;
  }

  Future<void> _refresh() async {
    try {
      await Future.wait([SessionScope.read(context).refreshProfile(), reload()]);
      if (mounted) setState(() => _error = null);
    } catch (e) {
      if (mounted) setState(() => _error = actionErrorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final profile = session.profile;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final roles = FormaRoles.of(context);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: FadeIn(
        key: ValueKey(profile != null),
        child: ListView(
          // Short page; build it all so tours can spotlight rows further down on small phones.
          scrollCacheExtent: const ScrollCacheExtent.pixels(5000),
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s16, AppSpace.gutter, AppSpace.s24),
          children: [
            if (profile == null)
              _error == null && !session.profileRefreshFailed
                  ? const _HomeSkeleton()
                  : AppAlert(
                      tone: Tone.error,
                      message: l10n.homeLoadFailed,
                      actionLabel: l10n.tryAgain,
                      onAction: _refresh,
                    )
            else ...[
              if (session.profileRefreshFailed) ...[
                // Showing the copy saved on the phone; the QR still works at reception.
                AppAlert(
                  tone: Tone.warning,
                  icon: session.offline ? Icons.wifi_off_rounded : null,
                  message: session.offline ? l10n.homeOfflineSaved : l10n.homeRefreshFailedSaved,
                  actionLabel: l10n.tryAgain,
                  onAction: _refresh,
                ),
                const SizedBox(height: AppSpace.s16),
              ],
              Text(
                l10n.greeting(profile.member.firstName),
                style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (profile.member.branch != null)
                Text(profile.member.branch!, style: text.bodySmall?.copyWith(color: roles.muted)),
              const SizedBox(height: AppSpace.gapSection),
              ..._alerts(profile.member),
              _BrandBlock(
                key: TourKeys.of('homePackage'),
                member: profile.member,
                subscription: profile.currentSubscription,
                shopLabel: _shopLabel(profile),
              ),
              if (!session.appConfig.isGuest) ...[
                const SizedBox(height: AppSpace.s12),
                OutlinedButton.icon(
                  key: TourKeys.of('homeScan'),
                  onPressed: _scan,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: Text(l10n.classScanButton),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                ),
              ],
              LateContent(
                children: [
                  if (_nextClass != null) ...[
                    SectionHeader(l10n.nextClass),
                    _NextClassRow(key: TourKeys.of('homeNextClass'), booking: _nextClass!),
                  ] else if (_nextClassKnown &&
                      _bookingOn &&
                      (ShellNavigator.maybeOf(context)?.has('schedule') ?? false)) ...[
                    SectionHeader(l10n.nextClass),
                    SurfaceCard(
                      key: TourKeys.of('homeBookClass'),
                      onTap: () => ShellNavigator.maybeOf(context)?.select('schedule'),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_month_outlined, color: roles.ink),
                          const SizedBox(width: AppSpace.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.homeBookClass, style: text.titleSmall),
                                Text(l10n.homeBookClassHint, style: text.bodySmall?.copyWith(color: roles.muted)),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: roles.muted, textDirection: Directionality.of(context)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              // Only with an active PT package: the backend sends `pt` only while sessions are left and it has not expired.
              if (session.appConfig.modules.coaching && !session.appConfig.isGuest && profile.member.pt != null) ...[
                const SizedBox(height: AppSpace.gapSection),
                CoachingEntryCard(key: TourKeys.of('homeCoaching')),
              ],
              if (session.appConfig.modules.training && !session.appConfig.isGuest) ...[
                const SizedBox(height: AppSpace.gapSection),
                TrainingEntryCard(key: TourKeys.of('homeTraining')),
              ],
              if (profile.member.pt != null) ...[
                SectionHeader(l10n.personalTraining),
                _PtRow(key: TourKeys.of('homePt'), pt: profile.member.pt!),
              ],
              LateContent(
                children: [
                  if (_occupancy?.branch(_occupancyBranch) case final b? when !b.isEmpty) ...[
                    SectionHeader(context.l10n.gymBusynessTitle),
                    GymBusynessCard(
                      key: TourKeys.of('homeBusy'),
                      occupancy: _occupancy!,
                      branchId: _occupancyBranch,
                      onBranchChanged: (id) => setState(() => _occupancyBranch = id),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _alerts(Member m) {
    final l10n = context.l10n;
    Widget alert(Tone tone, IconData icon, String text) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s12),
      child: AppAlert(tone: tone, icon: icon, message: text),
    );
    return [
      if (m.blocked) alert(Tone.error, Icons.block, l10n.membershipOnHold),
      if (m.suspendedUntil != null)
        alert(Tone.warning, Icons.pause_circle_outline, l10n.suspendedUntil(AppDates.date(context, m.suspendedUntil!))),
      if (m.freeze != null)
        alert(
          Tone.info,
          Icons.ac_unit,
          m.freeze!.endDate != null ? l10n.frozenUntil(AppDates.date(context, m.freeze!.endDate!)) : l10n.frozen,
        ),
    ];
  }
}

/// The one seed-coloured block on Home: package scoreboard on top, check-in pass below.
class _BrandBlock extends StatelessWidget {
  const _BrandBlock({super.key, required this.member, required this.subscription, this.shopLabel});
  final Member member;
  final Subscription? subscription;

  /// Text of the button that opens the Shop; null hides it.
  final String? shopLabel;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final sub = subscription;
    final soft = r.onPrimary.withValues(alpha: .8);
    final hasSessions = sub != null && sub.isSessionBased && (sub.sessionLimit ?? 0) > 0;
    final upcoming = sub?.status == SubscriptionStatus.upcoming;
    final showDays = sub?.endDate != null && !upcoming;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpace.s20),
      decoration: BoxDecoration(color: r.primary, borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: r.onPrimary),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (sub == null)
              Text(
                l10n.noActivePackage,
                style: text.bodyMedium?.copyWith(color: r.onPrimary, fontWeight: FontWeight.w600),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      sub.packageName,
                      style: text.titleMedium?.copyWith(color: r.onPrimary, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s8),
                  SubscriptionStatusChip(status: sub.status),
                ],
              ),
              if (hasSessions || showDays) ...[
                const SizedBox(height: AppSpace.s16),
                Wrap(
                  spacing: AppSpace.s24,
                  runSpacing: AppSpace.s12,
                  children: [
                    if (hasSessions)
                      Stat(
                        value: '${sub.sessionsLeft ?? 0}',
                        total: '${sub.sessionLimit}',
                        label: l10n.statSessionsLeft,
                      ),
                    if (showDays) Stat(value: '${sub.daysLeft ?? 0}', label: l10n.statDaysLeft),
                  ],
                ),
              ],
              if (hasSessions) ...[
                const SizedBox(height: AppSpace.s12),
                SegmentedBar(
                  total: sub.sessionLimit!,
                  filled: sub.sessionsLeft ?? 0,
                  onBrand: true,
                  semanticLabel: l10n.statSessionsLeft,
                ),
              ],
              if (sub.endDate != null || (upcoming && sub.startDate != null)) ...[
                const SizedBox(height: AppSpace.s8),
                Text(
                  upcoming && sub.startDate != null
                      ? l10n.startsOn(AppDates.date(context, sub.startDate!))
                      : l10n.endsOn(AppDates.date(context, sub.endDate!)),
                  style: text.bodySmall?.copyWith(color: soft),
                ),
              ],
            ],
            if (shopLabel != null) ...[
              const SizedBox(height: AppSpace.s16),
              FilledButton(
                onPressed: () => ShellNavigator.maybeOf(context)?.select('shop'),
                style: FilledButton.styleFrom(
                  backgroundColor: r.onPrimary,
                  foregroundColor: r.primary,
                  minimumSize: const Size.fromHeight(AppSpace.targetMin),
                ),
                child: Text(shopLabel!, textAlign: TextAlign.center),
              ),
            ],
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s16),
              child: Divider(height: 1, thickness: 1, color: r.onPrimary.withValues(alpha: .22)),
            ),
            _PassRow(key: TourKeys.of('homePass'), member: member),
          ],
        ),
      ),
    );
  }
}

/// QR tile (tap for full screen), name, member number and the hint.
class _PassRow extends StatelessWidget {
  const _PassRow({super.key, required this.member});
  final Member member;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final code = member.checkInCode;
    final soft = r.onPrimary.withValues(alpha: .85);
    return Row(
      children: [
        if (code != null)
          Semantics(
            button: true,
            label: l10n.qrFullScreen,
            child: GestureDetector(
              onTap: () => _openFullScreenQr(context, member),
              child: _QrTile(code: code, color: r.bar, size: 112),
            ),
          ),
        if (code != null) const SizedBox(width: AppSpace.s16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                member.name,
                style: text.titleSmall?.copyWith(color: r.onPrimary, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpace.s4),
              if (code != null)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text('#$code', style: ScoreText.num.copyWith(color: soft, letterSpacing: 2)),
                )
              else
                Text(l10n.noMemberIdYet, style: text.bodyMedium?.copyWith(color: soft)),
              if (code != null) ...[
                const SizedBox(height: AppSpace.s8),
                Row(
                  children: [
                    Icon(Icons.qr_code_2, size: 18, color: soft),
                    const SizedBox(width: AppSpace.s4),
                    Flexible(
                      child: Text(
                        l10n.showAtReception,
                        style: text.bodySmall?.copyWith(color: soft, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The check-in QR on its own white tile. It grows from the card into the full-screen page and back;
/// the tile travels with it, so the code stays solid on white and can be scanned at any moment.
class _QrTile extends StatelessWidget {
  const _QrTile({required this.code, required this.color, required this.size});
  final String code;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Hero(
    tag: 'check-in-qr',
    // A straight path: the default arc stretches the tile out of square on the way.
    createRectTween: (begin, end) => RectTween(begin: begin, end: end),
    child: Container(
      width: size,
      height: size,
      padding: const EdgeInsetsDirectional.all(AppSpace.s8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: QrImageView(
        data: code,
        padding: EdgeInsets.zero,
        version: QrVersions.auto,
        eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: color),
        dataModuleStyle: QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: color),
      ),
    ),
  );
}

/// A large QR on plain white, for scanners at the front desk.
void _openFullScreenQr(BuildContext context, Member member) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => _FullScreenQr(member: member)));

/// Full brightness and the screen kept on while it is open; both go back on close and when the app is left.
class _FullScreenQr extends StatefulWidget {
  const _FullScreenQr({required this.member});
  final Member member;

  @override
  State<_FullScreenQr> createState() => _FullScreenQrState();
}

class _FullScreenQrState extends State<_FullScreenQr> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    ScreenAwake.hold();
    ScreenAwake.fullBrightness(true);
    _lifecycle = AppLifecycleListener(
      onHide: () => ScreenAwake.fullBrightness(false),
      onShow: () => ScreenAwake.fullBrightness(true),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    ScreenAwake.fullBrightness(false);
    ScreenAwake.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext ctx) {
    final member = widget.member;
    final r = FormaRoles.of(ctx);
    final code = member.checkInCode!;
    final text = Theme.of(ctx).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white, // scanner-safe in every theme
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: r.bar,
          shape: const Border(),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          // The page is white in every theme: a solid bar-coloured button keeps the X visible in dark mode too.
          iconTheme: IconThemeData(color: r.bar),
          leadingWidth: 64,
          leading: Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpace.s12),
            child: Center(
              child: IconButton.filled(
                icon: const Icon(Icons.close),
                tooltip: MaterialLocalizations.of(ctx).closeButtonTooltip,
                style: IconButton.styleFrom(
                  backgroundColor: r.bar,
                  foregroundColor: r.onBar,
                  minimumSize: const Size.square(48),
                ),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _QrTile(code: code, color: r.bar, size: 276), // The code itself is 260.
              const SizedBox(height: AppSpace.s16),
              Text(member.name, style: text.titleLarge?.copyWith(color: r.bar)),
              const SizedBox(height: AppSpace.s4),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text('#$code', style: ScoreText.code.copyWith(color: r.bar)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextClassRow extends StatelessWidget {
  const _NextClassRow({super.key, required this.booking});
  final MyBooking booking;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final minutes = booking.endAt.difference(booking.startAt).inMinutes;
    final awaitingCard = booking.order?.awaitingCard ?? false;
    final (String label, Tone tone) = switch (booking.status) {
      'reserved' when awaitingCard => (l10n.bookingPayByCard, Tone.warning),
      'reserved' => (l10n.bookedPayAtGym, Tone.warning),
      _ => (l10n.bookedLabel, Tone.success),
    };
    final nav = ShellNavigator.maybeOf(context);
    return SurfaceCard(
      onTap: nav?.has('schedule') ?? false ? () => nav!.showScheduleDay(booking.startAt) : null,
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppDates.time(context, booking.startAt), style: ScoreText.num.copyWith(color: r.ink)),
                if (minutes > 0) Text(l10n.minutesShort(minutes), style: text.bodySmall?.copyWith(color: r.muted)),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.name, style: text.titleSmall),
                Text(AppDates.day(context, booking.startAt), style: text.bodySmall?.copyWith(color: r.muted)),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s8),
          Flexible(
            child: StatusChip(label: label, tone: tone),
          ),
        ],
      ),
    );
  }
}

class _PtRow extends StatelessWidget {
  const _PtRow({super.key, required this.pt});
  final PtSummary pt;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return SurfaceCard(
      child: Row(
        children: [
          DefaultTextStyle.merge(
            style: TextStyle(color: r.ink),
            child: Stat(value: '${pt.left}', total: '${pt.total}', size: StatSize.sm),
          ),
          const SizedBox(width: AppSpace.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.sessionsLeftOf(pt.left, pt.total), style: text.titleSmall),
                if (pt.expiresAt != null)
                  Text(
                    l10n.expiresOn(AppDates.date(context, pt.expiresAt!)),
                    style: text.bodySmall?.copyWith(color: r.muted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Content-shaped placeholder while the profile loads.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Skeleton.line(width: 160),
      SizedBox(height: AppSpace.s8),
      Skeleton.line(width: 90),
      SizedBox(height: AppSpace.gapSection),
      Skeleton.block(height: 320),
      SizedBox(height: AppSpace.gapMajor),
      Skeleton.line(width: 110),
      SizedBox(height: AppSpace.s8),
      Skeleton.block(height: 72),
    ],
  );
}
