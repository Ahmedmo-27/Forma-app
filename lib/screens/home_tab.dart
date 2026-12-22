import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/screen_awake.dart';
import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../models/catalog.dart';
import '../models/member_actions.dart';
import '../models/member_profile.dart';
import '../models/occupancy.dart';
import '../models/visit_progress.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import '../widgets/action_feedback.dart';
import '../widgets/catalog_widgets.dart' show formatAmount;
import '../widgets/gym_busyness_card.dart';
import '../widgets/gallery_section.dart';
import '../widgets/progress_card.dart';
import '../widgets/reload_on_show.dart';
import 'class_scan_screen.dart';
import 'coaching/coaching_screen.dart';
import 'home_shell.dart';
import 'schedule_tab.dart' show bookClass;
import 'training/training_screen.dart';

/// Home offers Renew from this many days or sessions left.
const _renewDays = 7;
const _renewSessions = 2;

/// The longest Home waits for a slow answer; what comes later opens in its place.
const _settleLimit = Duration(seconds: 4);

/// Greeting, the brand block (current package scoreboard + check-in pass),
/// the next class, how busy the gym is, progress, coaching and training, and the gallery.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with ReloadOnShow {
  String? _error;
  MyBooking? _nextClass;

  /// With nothing booked: the class to offer, and whether several branches make its branch worth naming.
  ScheduleSlot? _offer;
  bool _offerBranch = false;
  bool _booking = false;

  /// The next class's photo link. Each load signs a new link; the old one stays while it is the same picture,
  /// so the photo is not downloaded and faded in again.
  String? _classPhoto;

  /// The bookings answered at least once, so "Book a class" never flashes while they load.
  bool _nextClassKnown = false;
  GymOccupancy? _occupancy;
  String? _occupancyBranch;
  VisitProgress? _progress;
  Timer? _occupancyTimer;

  /// The class, busyness and progress have each answered once, or [_settleLimit] has passed. Until then
  /// placeholders stand below the pass, so the page appears together instead of piece by piece.
  bool _settled = false;
  Timer? _settleTimer;
  bool? _wasFailing;

  /// Tells the gallery to load again too.
  int _reloads = 0;
  late final ValueNotifier<int> _classCheckIns;

  @override
  Future<void> reload() => Future.wait([
    Future.wait([_loadNextClass(), _loadOccupancy(), _loadProgress()]).then((_) {
      if (mounted) setState(() => _reloads++);
      _settle();
    }),
    _loadWorkout(),
  ]);

  void _settle() {
    _settleTimer?.cancel();
    if (mounted && !_settled) setState(() => _settled = true);
  }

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
      _occupancyTimer ??= Timer.periodic(const Duration(minutes: 2), (_) {
        setState(() {}); // "Starts in" counts down too.
        _loadOccupancy();
        // The class shown is over, or the one offered has started: on to the next.
        final until = _nextClass?.endAt ?? _offer?.startAt;
        if (until != null && !until.isAfter(clock.now()) && !_booking) _loadNextClass();
      });
    } else {
      _occupancyTimer?.cancel();
      _occupancyTimer = null;
    }
  }

  @override
  void initState() {
    super.initState();
    _settleTimer = Timer(_settleLimit, _settle);
    _classCheckIns = SessionScope.read(context).classCheckIns..addListener(reload);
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
    _settleTimer?.cancel();
    _classCheckIns.removeListener(reload);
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

  /// Streak, month ring and badges from the latest check-ins. A failed refresh keeps the last answer.
  Future<void> _loadProgress() async {
    final config = SessionScope.read(context).appConfig;
    if (config.isGuest || !config.progress) {
      if (_progress != null) setState(() => _progress = null);
      return;
    }
    try {
      final page = await SessionScope.read(context).attendance(limit: 100);
      final visits = page.items.map((c) => c.at).whereType<DateTime>();
      if (mounted) setState(() => _progress = VisitProgress.from(visits, total: page.total, now: clock.now()));
    } catch (_) {}
  }

  /// Today's workout for the phone's home-screen widget; Home itself shows none of it.
  Future<void> _loadWorkout() async {
    final session = SessionScope.read(context);
    if (session.appConfig.isGuest || !session.appConfig.modules.coaching) return;
    try {
      await coachingApiFor(session).today();
    } catch (_) {}
  }

  bool get _bookingOn {
    final config = SessionScope.read(context).appConfig;
    return config.modules.booking && !config.isGuest;
  }

  /// The next class the member is booked into. A failed refresh keeps the last answer.
  Future<void> _loadNextClass() async {
    if (!_bookingOn) {
      if (_nextClass != null || _offer != null) setState(() => _nextClass = _offer = null);
      return;
    }
    final offerOn = SessionScope.read(context).appConfig.classOffer && (ShellNavigator.maybeOf(context)?.has('schedule') ?? false);
    try {
      final bookings = await SessionScope.read(context).myBookings();
      final upcoming = bookings.upcoming.where((b) => b.isActive && b.endAt.isAfter(clock.now())).toList()
        ..sort((a, b) => a.startAt.compareTo(b.startAt));
      Schedule? schedule;
      if (upcoming.isEmpty && offerOn && mounted) {
        try {
          schedule = await SessionScope.read(context).catalogSchedule();
        } catch (_) {} // The plain "Book a class" row stands in.
      }
      if (mounted) {
        setState(() {
          _nextClass = upcoming.isEmpty ? null : upcoming.first;
          // Sorted by time. One in the member's package comes before one they pay for.
          final open = (schedule?.slots ?? const <ScheduleSlot>[]).where((s) => s.bookable != null);
          _offer = open.where((s) => s.bookable == 'package').firstOrNull ?? open.firstOrNull;
          _offerBranch = (schedule?.branches.length ?? 0) > 1;
          final photo = _nextClass?.image ?? (_offer?.look == 'icons' ? null : _offer?.image);
          if (photo?.split('?').first != _classPhoto?.split('?').first) _classPhoto = photo;
          _nextClassKnown = true;
        });
      }
    } catch (_) {}
  }

  Future<void> _book(ScheduleSlot slot) async {
    final asked = await bookClass(
      context,
      slot,
      onStart: () => setState(() => _booking = true),
      // Shown at once, so a failed reload cannot offer the same class again.
      onBooked: (b) => setState(() {
        _nextClass = b;
        _offer = null;
      }),
    );
    if (!asked || !mounted) return;
    await _loadNextClass();
    if (mounted) setState(() => _booking = false);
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
    final nav = ShellNavigator.maybeOf(context);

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
                PressScale(
                  key: TourKeys.of('homeScan'),
                  builder: (context, states) => OutlinedButton.icon(
                    statesController: states,
                    onPressed: () => scanClassQr(context),
                    icon: const Icon(Icons.qr_code_scanner),
                    label: Text(l10n.classScanButton),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  ),
                ),
              ],
              if (!_settled)
                _BelowPassSkeleton(booking: _bookingOn, progress: session.appConfig.progress)
              else
                FadeIn(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                    LateContent(
                      children: [
                        if (_nextClass != null) ...[
                          SectionHeader(l10n.nextClass),
                          _NextClassRow(key: TourKeys.of('homeNextClass'), booking: _nextClass!, photo: _classPhoto),
                        ] else if (_offer case final slot?) ...[
                          SectionHeader(l10n.homeBookClass),
                          _ClassCard(
                            key: TourKeys.of('homeBookClass'),
                            name: slot.name,
                            startAt: slot.startAt,
                            endAt: slot.endAt,
                            place: _offerBranch ? slot.branch.name : '',
                            photo: _classPhoto,
                            chip: slot.bookable == 'package'
                                ? StatusChip(label: l10n.inYourPackage, tone: Tone.success)
                                : slot.dropInPrice == null
                                ? null
                                : StatusChip(label: l10n.dropInPrice(formatAmount(slot.dropInPrice!)), tone: Tone.info),
                            onBook: _booking ? null : () => _book(slot),
                            booking: _booking,
                          ),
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
                    LateContent(
                      children: [
                        if (_occupancy?.branch(_occupancyBranch) case final b? when !b.isEmpty) ...[
                          SectionHeader(l10n.gymBusynessTitle),
                          GymBusynessCard(
                            key: TourKeys.of('homeBusy'),
                            occupancy: _occupancy!,
                            branchId: _occupancyBranch,
                            onBranchChanged: (id) => setState(() => _occupancyBranch = id),
                          ),
                        ],
                      ],
                    ),
                    LateContent(
                      children: [
                        if (_progress != null && !session.appConfig.isGuest && session.appConfig.progress) ...[
                          SectionHeader(l10n.progressTitle),
                          ProgressCard(
                            key: TourKeys.of('homeProgress'),
                            progress: _progress!,
                            // No session limit: unlimited check-ins, so no visit goal to count against.
                            unlimited: profile.currentSubscription?.unlimitedVisits ?? false,
                            onTap: nav == null ? null : () => nav.select('checkins'),
                          ),
                        ],
                      ],
                    ),
                    // Only with an active PT package: the backend sends `pt` only while sessions are left and it has not expired.
                    if (session.appConfig.modules.coaching && !session.appConfig.isGuest && profile.member.pt != null) ...[
                      const SizedBox(height: AppSpace.gapSection),
                      CoachingEntryCard(key: TourKeys.of('homeCoaching'), pt: profile.member.pt),
                    ],
                    if (session.appConfig.modules.training && !session.appConfig.isGuest) ...[
                      const SizedBox(height: AppSpace.gapSection),
                      TrainingEntryCard(key: TourKeys.of('homeTraining')),
                    ],
                    // The coaching card carries the balance when there is one.
                    if (!session.appConfig.modules.coaching && profile.member.pt != null) ...[
                      SectionHeader(l10n.personalTraining),
                      _PtRow(key: TourKeys.of('homePt'), pt: profile.member.pt!),
                    ],
                    LateContent(children: [GallerySection(reloads: _reloads)]),
                    ],
                  ),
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

    return BrandBlock(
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
              PressScale(
                builder: (context, states) => FilledButton(
                  statesController: states,
                  onPressed: () => ShellNavigator.maybeOf(context)?.select('shop'),
                  style: FilledButton.styleFrom(
                    backgroundColor: r.onPrimary,
                    foregroundColor: r.primary,
                    minimumSize: const Size.fromHeight(AppSpace.targetMin),
                  ),
                  child: Text(shopLabel!, textAlign: TextAlign.center),
                ),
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
              onTap: () => openFullScreenQr(context, member),
              child: Pulse(color: r.onPrimary, child: _QrTile(code: code, color: r.bar, size: 112)),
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
void openFullScreenQr(BuildContext context, Member member) =>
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
  const _NextClassRow({super.key, required this.booking, this.photo});
  final MyBooking booking;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final awaitingCard = booking.order?.awaitingCard ?? false;
    final (String label, Tone tone) = switch (booking.status) {
      'reserved' when awaitingCard => (l10n.bookingPayByCard, Tone.warning),
      'reserved' => (l10n.bookedPayAtGym, Tone.warning),
      _ => (l10n.bookedLabel, Tone.success),
    };
    return _ClassCard(
      name: booking.name,
      startAt: booking.startAt,
      endAt: booking.endAt,
      photo: photo,
      chip: StatusChip(label: label, tone: tone),
    );
  }
}

/// A class on Home, over its photo when the gym has one. A tap opens its day in the Schedule.
class _ClassCard extends StatelessWidget {
  const _ClassCard({
    super.key,
    required this.name,
    required this.startAt,
    required this.endAt,
    this.place = '',
    this.photo,
    this.chip,
    this.onBook,
    this.booking,
  });

  final String name;
  final DateTime startAt;
  final DateTime endAt;

  /// The branch, when it is worth naming.
  final String place;
  final Widget? chip;

  /// [booking] is null for a class already booked: no Book button.
  final VoidCallback? onBook;
  final bool? booking;

  /// The class photo, when the gym has one; the plain card otherwise.
  final String? photo;

  /// "Starts in 2h 15m" on the last day before the class, "On now" during it, null earlier and once it is over.
  String? _startsIn(AppLocalizations l10n) {
    final now = clock.now();
    if (!endAt.isAfter(now)) return null;
    if (!startAt.isAfter(now)) return l10n.classOnNow;
    // Rounded up, so it never says 0 minutes.
    final left = (startAt.difference(now).inSeconds / 60).ceil();
    if (left >= 24 * 60) return null;
    final (h, m) = (left ~/ 60, left % 60);
    return l10n.classStartsIn(h == 0 ? l10n.minutesShort(m) : (m == 0 ? l10n.hoursLeft(h) : l10n.hoursMinutesLeft(h, m)));
  }

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final minutes = endAt.difference(startAt).inMinutes;
    final nav = ShellNavigator.maybeOf(context);
    final onTap = nav?.has('schedule') ?? false ? () => nav!.showScheduleDay(startAt) : null;
    final startsIn = _startsIn(l10n);
    final day = [AppDates.day(context, startAt), if (place.isNotEmpty) place].join(' · ');
    final book = booking == null
        ? null
        : FilledButton(
            onPressed: onBook,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSpace.targetMin)),
            child: BusySwap(busy: booking!, child: Text(l10n.bookClass)),
          );
    if (photo case final photo?) {
      // Large text fills more of the card, so the whole photo goes dark behind it.
      final big = MediaQuery.textScalerOf(context).scale(1) > 1.3;
      final small = text.bodyMedium?.copyWith(color: Colors.white);
      return SurfaceCard(
        padding: EdgeInsetsDirectional.zero,
        onTap: onTap,
        child: Stack(
          children: [
            // Dark while the photo loads, or if it can't: the white text reads either way.
            Positioned.fill(child: ColoredBox(color: r.bar)),
            Positioned.fill(
              child: AppImage(photo, excludeFromSemantics: true, fallback: const SizedBox.shrink()),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, .55, 1],
                    colors: [for (final a in [big ? .65 : .1, .65, .85]) Colors.black.withValues(alpha: a)],
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 180, minWidth: double.infinity),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpace.s16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (chip != null) Align(alignment: AlignmentDirectional.topEnd, child: chip),
                    const SizedBox(height: AppSpace.s16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (startsIn != null) Text(startsIn, style: small?.copyWith(fontWeight: FontWeight.w700)),
                        Text(name, style: text.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                        Wrap(
                          spacing: AppSpace.s8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(AppDates.time(context, startAt), style: ScoreText.time.copyWith(color: Colors.white)),
                            if (minutes > 0) Text(l10n.minutesShort(minutes), style: small),
                            Text(day, style: small),
                          ],
                        ),
                        if (book != null) ...[const SizedBox(height: AppSpace.s12), book],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
    return SurfaceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 64,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppDates.time(context, startAt), style: ScoreText.num.copyWith(color: r.ink)),
                    if (minutes > 0) Text(l10n.minutesShort(minutes), style: text.bodySmall?.copyWith(color: r.muted)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: text.titleSmall),
                    Text(day, style: text.bodySmall?.copyWith(color: r.muted)),
                    if (startsIn != null)
                      Text(startsIn, style: text.bodySmall?.copyWith(color: r.primaryInk, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              if (chip != null) ...[const SizedBox(width: AppSpace.s8), Flexible(child: chip!)],
            ],
          ),
          if (book != null) ...[const SizedBox(height: AppSpace.s12), book],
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

/// Stands in for the cards below the pass until they can all show together.
class _BelowPassSkeleton extends StatelessWidget {
  const _BelowPassSkeleton({required this.booking, required this.progress});
  final bool booking;
  final bool progress;

  @override
  Widget build(BuildContext context) {
    List<Widget> titled(double height) => [
      const SizedBox(height: AppSpace.gapSection),
      const Skeleton.line(width: 110),
      const SizedBox(height: AppSpace.s8),
      Skeleton.block(height: height),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (booking) ...titled(160),
        ...titled(112), // How busy.
        if (progress) ...titled(160),
      ],
    );
  }
}
