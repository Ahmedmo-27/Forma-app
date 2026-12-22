import 'dart:async';

import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';

import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';
import '../models/catalog.dart';
import '../models/member_actions.dart';
import '../state/session_scope.dart';
import '../widgets/action_feedback.dart';
import '../ui/ui.dart';
import '../widgets/catalog_widgets.dart';
import '../widgets/reload_on_show.dart';
import 'card_pay_screen.dart';
import 'home_shell.dart' show ShellNavigator;

/// Books [slot], asking first how to pay when it is not in the member's package. [onStart] runs once the member has
/// agreed. False when they backed out before that; otherwise the slot may have changed, booked or not.
Future<bool> bookClass(
  BuildContext context,
  ScheduleSlot slot, {
  required VoidCallback onStart,
  void Function(MyBooking booking)? onBooked,
}) async {
  final l10n = context.l10n;
  final session = SessionScope.read(context);
  final config = session.appConfig;
  final dropIn = slot.bookable == 'drop_in';
  String? mode;
  if (dropIn) {
    mode = await showPayOptionSheet(context, modes: config.dropInPaymentModes, holdHours: config.holdHours);
    if (mode == null || !context.mounted) return false;
  }
  final card = mode == 'online';
  final body = [
    if (card && slot.dropInPrice != null)
      l10n.bookingDropInCardBody(formatAmount(slot.dropInPrice!))
    else if (slot.dropInPrice != null)
      l10n.bookingDropInBody(formatAmount(slot.dropInPrice!))
    else
      l10n.bookingDropInBodyNoPrice,
    if (!card) l10n.cancelUntil(config.cancelCutoffHours),
  ].join('\n\n');
  final held = slot.hasHeldSpot;
  // In the member's package: one tap books it. Only a class they pay for asks first.
  final ok =
      !dropIn ||
      await confirmAction(
        context,
        title: '${l10n.bookingConfirmTitle}\n${slot.name} · ${AppDates.time(context, slot.startAt)}',
        body: body,
        confirmLabel: card ? l10n.continueToPayment : l10n.confirmBooking,
      );
  if (!ok || !context.mounted) return false;
  onStart();
  try {
    final booking = await session.bookSlot(slot.id, paymentMode: mode);
    if (context.mounted) onBooked?.call(booking);
    final orderRef = booking.order;
    if (card && orderRef != null) {
      // The seat is held while the member pays; an unpaid card booking lapses by itself.
      final order = await session.order(orderRef.id);
      if (!context.mounted) return true;
      await Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => CardPayScreen(order: order)));
      return true;
    }
    AppHaptics.success();
    if (context.mounted) showActionSnack(context, held ? l10n.spotClaimed : l10n.bookingDone);
  } catch (e) {
    if (context.mounted) showActionSnack(context, actionErrorText(context, e), error: true);
  }
  return true;
}

/// Upcoming classes for the next days: a day strip, then that day's classes. With the
/// booking module on, each class has a Book (or Cancel booking) button; the
/// server says whether it is included in the package or a drop-in, paid at the
/// gym or by card in the app. A full class offers its waitlist: the member's
/// place in line, and when a seat opens for them, a countdown and Claim spot.
class ScheduleTab extends StatefulWidget {
  const ScheduleTab({super.key});

  @override
  State<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<ScheduleTab> with ReloadOnShow {
  Schedule? _schedule;
  String? _branchId;

  /// The branch [_schedule] is for; differs from [_branchId] while another one loads.
  String? _loadedBranchId;
  bool _failed = false;
  String? _busySlotId;
  DateTime? _day;

  /// Where the picked day's classes come in from: 1 the end side (a later day), -1 the start side.
  int _dayFrom = 0;

  ValueNotifier<DateTime?>? _askedDay;

  @override
  Future<void> reload() => _load();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final asked = ShellNavigator.maybeOf(context)?.scheduleDay;
    if (identical(asked, _askedDay)) return;
    _askedDay?.removeListener(_showAskedDay);
    _askedDay = asked?..addListener(_showAskedDay);
    _showAskedDay();
  }

  @override
  void dispose() {
    _askedDay?.removeListener(_showAskedDay);
    super.dispose();
  }

  /// Home's next class: open on its day.
  void _showAskedDay() {
    final day = _askedDay?.value;
    if (day == null || day == _day || !mounted) return;
    setState(() {
      _dayFrom = 0;
      _day = day;
    });
  }

  /// Time, length, coach, branch, seats, price and the cancellation rule, with the row's own action.
  void _showDetails(ScheduleSlot slot) {
    final l10n = context.l10n;
    final config = SessionScope.read(context).appConfig;
    void run(VoidCallback? action) {
      Navigator.pop(context);
      action?.call();
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        final r = FormaRoles.of(ctx);
        final text = Theme.of(ctx).textTheme;
        final minutes = slot.endAt.difference(slot.startAt).inMinutes;
        final booked = slot.isBooked || slot.mine;
        Widget line(IconData icon, String value) => Padding(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: r.muted),
              const SizedBox(width: AppSpace.s12),
              Expanded(child: Text(value, style: text.bodyMedium)),
            ],
          ),
        );
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(slot.name, style: text.titleLarge),
                const SizedBox(height: AppSpace.s12),
                line(
                  Icons.schedule_outlined,
                  [AppDates.dateTime(ctx, slot.startAt), if (minutes > 0) l10n.minutesShort(minutes)].join(' · '),
                ),
                if (slot.coaches.isNotEmpty) line(Icons.sports_outlined, AppDates.list(ctx, slot.coaches)),
                if (slot.branch.name.isNotEmpty) line(Icons.location_on_outlined, slot.branch.name),
                if (!booked)
                  line(Icons.event_seat_outlined, slot.isFull ? l10n.classFull : l10n.seatsLeft(slot.seatsLeft)),
                if (slot.bookable == 'package')
                  line(Icons.card_membership_outlined, l10n.inYourPackage)
                else if (slot.dropInPrice != null)
                  line(Icons.payments_outlined, l10n.dropInPrice(formatAmount(slot.dropInPrice!))),
                // Same rule as the row: a paid booking cannot be cancelled in the app.
                if (config.modules.booking && !slot.isPaidBooking)
                  line(Icons.info_outline, l10n.cancelUntil(config.cancelCutoffHours)),
                const SizedBox(height: AppSpace.s8),
                if (config.modules.booking)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: ClassSlotAction(
                      slot: slot,
                      onBook: () => run(() => _book(slot)),
                      onCancel: () => run(() => _cancel(slot)),
                      onJoinWaitlist: () => run(() => _joinWaitlist(slot)),
                      onLeaveWaitlist: () => run(() => _leaveWaitlist(slot)),
                    ),
                  ),
                if (booked) ...[
                  const SizedBox(height: AppSpace.s8),
                  OutlinedButton.icon(
                    onPressed: () => _addToCalendar(slot),
                    icon: const Icon(Icons.event_available_outlined),
                    label: Text(l10n.addToCalendar),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSpace.targetMin)),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _addToCalendar(ScheduleSlot slot) async {
    final failed = context.l10n.calendarFailed;
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await Add2Calendar.addEvent2Cal(
        Event(
          title: slot.name,
          location: slot.branch.name.isEmpty ? SessionScope.read(context).gym?.name : slot.branch.name,
          startDate: slot.startAt,
          endDate: slot.endAt,
        ),
      );
    } catch (_) {}
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  Future<void> _load() async {
    final branchId = _branchId;
    try {
      final schedule = await SessionScope.read(context).catalogSchedule(branchId: branchId);
      if (!mounted || branchId != _branchId) return; // Another branch was picked meanwhile.
      setState(() {
        _schedule = schedule;
        _loadedBranchId = branchId;
        _failed = false;
      });
    } catch (_) {
      if (mounted && branchId == _branchId) setState(() => _failed = true);
    }
  }

  void _pickBranch(String? id) {
    setState(() {
      _branchId = id;
      _failed = false;
    });
    _load();
  }

  Future<void> _book(ScheduleSlot slot) async {
    if (!await bookClass(context, slot, onStart: () => setState(() => _busySlotId = slot.id)) || !mounted) return;
    // The spinner stays until the new state is here, so the old button does not flash back.
    await _load();
    if (mounted) setState(() => _busySlotId = null);
  }

  Future<void> _cancel(ScheduleSlot slot) async {
    final l10n = context.l10n;
    final session = SessionScope.read(context);
    final ok = await confirmAction(
      context,
      title: l10n.cancelBookingConfirm,
      body: '${slot.name} · ${AppDates.dateTime(context, slot.startAt)}',
      confirmLabel: l10n.cancelBooking,
      cancelLabel: l10n.keepIt,
    );
    if (!ok || !mounted || slot.bookingId == null) return;
    setState(() => _busySlotId = slot.id);
    try {
      await session.cancelBooking(slot.bookingId!);
      if (mounted) showActionSnack(context, l10n.bookingCancelled);
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    } finally {
      // The spinner stays until the new state is here, so the old button does not flash back.
      await _load();
      if (mounted) setState(() => _busySlotId = null);
    }
  }

  Future<void> _joinWaitlist(ScheduleSlot slot) async {
    final l10n = context.l10n;
    final session = SessionScope.read(context);
    final ok = await confirmAction(
      context,
      title: '${l10n.waitlistJoinTitle}\n${slot.name} · ${AppDates.time(context, slot.startAt)}',
      body: l10n.waitlistJoinBody,
      confirmLabel: l10n.joinWaitlist,
    );
    if (!ok || !mounted) return;
    setState(() => _busySlotId = slot.id);
    try {
      await session.joinWaitlist(slot.id);
      if (mounted) showActionSnack(context, l10n.waitlistJoined);
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    } finally {
      // The spinner stays until the new state is here, so the old button does not flash back.
      await _load();
      if (mounted) setState(() => _busySlotId = null);
    }
  }

  Future<void> _leaveWaitlist(ScheduleSlot slot) async {
    final l10n = context.l10n;
    final session = SessionScope.read(context);
    final ok = await confirmAction(
      context,
      title: l10n.waitlistLeaveConfirm,
      body: [
        '${slot.name} · ${AppDates.dateTime(context, slot.startAt)}',
        if (slot.hasHeldSpot) l10n.waitlistLeaveHeldBody,
      ].join('\n\n'),
      confirmLabel: l10n.leaveWaitlist,
      cancelLabel: l10n.keepIt,
    );
    if (!ok || !mounted) return;
    setState(() => _busySlotId = slot.id);
    try {
      await session.leaveWaitlist(slot.id);
      if (mounted) showActionSnack(context, l10n.waitlistLeft);
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    } finally {
      // The spinner stays until the new state is here, so the old button does not flash back.
      await _load();
      if (mounted) setState(() => _busySlotId = null);
    }
  }

  /// The days the strip shows: today through the schedule window.
  List<DateTime> _windowDays(Schedule schedule) {
    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    return [for (var i = 0; i < schedule.days; i++) DateTime(today.year, today.month, today.day + i)];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final schedule = _schedule;
    final canBook = SessionScope.of(context).appConfig.modules.booking;
    final otherBranch = _branchId != _loadedBranchId;

    // Group by the phone's calendar day; slots arrive sorted by start time.
    final byDay = <DateTime, List<ScheduleSlot>>{};
    for (final slot in schedule?.slots ?? const <ScheduleSlot>[]) {
      final day = DateTime(slot.startAt.year, slot.startAt.month, slot.startAt.day);
      (byDay[day] ??= []).add(slot);
    }
    final days = schedule == null ? <DateTime>[] : _windowDays(schedule);
    // Slots past the window still get a day (the server decides the window).
    for (final d in byDay.keys) {
      if (!days.contains(d)) days.add(d);
    }
    days.sort();
    final selected = days.contains(_day)
        ? _day!
        : days.firstWhere(byDay.containsKey, orElse: () => days.isEmpty ? DateTime(0) : days.first);
    final slots = byDay[selected] ?? const <ScheduleSlot>[];
    final firstFull = slots.where((s) => s.isFull && s.bookingId == null).firstOrNull;
    final firstDropIn = slots.where((s) => s.bookable == 'drop_in').firstOrNull;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s16, AppSpace.gutter, AppSpace.s24),
        children: [
          if (!canBook) ...[const VisitReceptionCard(), const SizedBox(height: AppSpace.s12)],
          if ((schedule?.branches.length ?? 0) > 1) ...[
            SingleChildScrollView(
              key: TourKeys.of('scheduleBranches'),
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (id, name) in [
                    (null, l10n.allBranches),
                    for (final b in schedule!.branches) (b.id, b.name),
                  ])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: AppSpace.s8),
                      child: ChoiceChip(
                        label: Text(name),
                        selected: _branchId == id,
                        onSelected: (_) => _pickBranch(id),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.s12),
          ],
          if (_failed && (schedule == null || otherBranch))
            EmptyState(
              icon: Icons.cloud_off_outlined,
              message: l10n.scheduleLoadFailed,
              actionLabel: l10n.tryAgain,
              onAction: () => _pickBranch(_branchId),
            )
          else if (schedule == null)
            const _ScheduleSkeleton()
          else
            FadeIn(
              child: StaleContent(
                stale: otherBranch,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (byDay.isEmpty)
                      EmptyState(
                        key: TourKeys.of('scheduleEmpty'),
                        icon: Icons.calendar_month_outlined,
                        message: l10n.noClassesNextDays(schedule.days),
                      )
                    else ...[
                      _DayStrip(
                        key: TourKeys.of('scheduleDays'),
                        days: days,
                        selected: selected,
                        hasClasses: byDay.containsKey,
                        onSelected: (d) {
                          if (d == selected) return;
                          AppHaptics.tick();
                          setState(() {
                            _dayFrom = d.compareTo(selected).sign;
                            _day = d;
                          });
                        },
                      ),
                      // The old day leaves at once: both days use the same tour keys.
                      FadeIn(
                        key: ValueKey(selected),
                        play: _dayFrom != 0,
                        from: Offset(
                          AppSpace.s24 * (Directionality.of(context) == TextDirection.rtl ? -_dayFrom : _dayFrom),
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SectionHeader(AppDates.day(context, selected)),
                            if (slots.isEmpty)
                              EmptyState(
                                key: TourKeys.of('scheduleDayEmpty'),
                                icon: Icons.event_busy_outlined,
                                message: l10n.noClassesThisDay,
                              )
                            else
                              for (final slot in slots)
                                Padding(
                                  // Tour targets: the day's first class, first full class and first drop-in.
                                  key: slot == slots.first ? TourKeys.of('scheduleSlot0') : null,
                                  padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
                                  child: KeyedSubtree(
                                    key: slot == firstFull ? TourKeys.of('scheduleFull0') : null,
                                    child: KeyedSubtree(
                                      key: slot == firstDropIn ? TourKeys.of('scheduleDropIn0') : null,
                                      child: ClassSlotRow(
                                        slot: slot,
                                        busy: _busySlotId == slot.id,
                                        onTap: () => _showDetails(slot),
                                        onBook: () => _book(slot),
                                        onCancel: () => _cancel(slot),
                                        onJoinWaitlist: () => _joinWaitlist(slot),
                                        onLeaveWaitlist: () => _leaveWaitlist(slot),
                                        // The hold ran out: the server has moved the seat on.
                                        onHoldExpired: _load,
                                      ),
                                    ),
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Stands in for the day strip and its classes.
class _ScheduleSkeleton extends StatelessWidget {
  const _ScheduleSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Skeleton.block(height: 72),
      SizedBox(height: AppSpace.gapSection),
      Skeleton.line(width: 140),
      SizedBox(height: AppSpace.s12),
      SkeletonList.cards(count: 4, height: 80, gap: AppSpace.s8),
    ],
  );
}

/// Horizontal day picker: weekday + big day number; the selected day is an ink
/// block. Days without classes stay selectable but quiet.
class _DayStrip extends StatelessWidget {
  const _DayStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.hasClasses,
    required this.onSelected,
  });

  final List<DateTime> days;
  final DateTime selected;
  final bool Function(DateTime) hasClasses;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    // Grows with the reader's text size so the weekday and number never clip.
    final k = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return Container(
      height: 72 * k,
      decoration: BoxDecoration(color: r.surfaceSunken, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.all(AppSpace.s4),
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s4),
        itemBuilder: (context, i) {
          final d = days[i];
          final on = d == selected;
          final fg = on ? r.onInk : (hasClasses(d) ? r.ink : r.subtle);
          return Semantics(
            button: true,
            selected: on,
            label: AppDates.day(context, d),
            excludeSemantics: true,
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.fast),
              curve: AppMotion.ease,
              decoration: BoxDecoration(
                color: on ? r.ink : r.ink.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: () => onSelected(d),
                  child: SizedBox(
                    width: 56 * k,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: AppMotion.of(context, AppMotion.fast),
                          style: DefaultTextStyle.of(context).style
                              .merge(text.labelSmall)
                              .copyWith(color: on ? r.onInk : r.muted, letterSpacing: 0),
                          child: Text(AppDates.weekdayShort(context, d), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        AnimatedDefaultTextStyle(
                          duration: AppMotion.of(context, AppMotion.fast),
                          style: DefaultTextStyle.of(context).style.merge(ScoreText.time).copyWith(color: fg),
                          child: Text('${d.day}'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// One class: time in numerals, name and coach, seats or price, then the
/// action (Book, Join waitlist, Claim spot) or the state (Booked, You're in,
/// place on the waitlist, Full).
class ClassSlotRow extends StatelessWidget {
  const ClassSlotRow({
    super.key,
    required this.slot,
    this.busy = false,
    required this.onBook,
    required this.onCancel,
    this.onJoinWaitlist,
    this.onLeaveWaitlist,
    this.onHoldExpired,
    this.onTap,
  });
  final ScheduleSlot slot;
  final bool busy;
  final VoidCallback onBook;
  final VoidCallback onCancel;
  final VoidCallback? onJoinWaitlist;
  final VoidCallback? onLeaveWaitlist;
  final VoidCallback? onHoldExpired;

  /// Opens the class details; the action buttons keep their own one tap.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final minutes = slot.endAt.difference(slot.startAt).inMinutes;
    final who = [
      if (slot.coaches.isNotEmpty) AppDates.list(context, slot.coaches),
      if (slot.branch.name.isNotEmpty) slot.branch.name,
    ].join(' · ');
    final terms = [
      if (!slot.isBooked && !slot.mine && !slot.isFull) l10n.seatsLeft(slot.seatsLeft),
      if (slot.isFull && !slot.isBooked && !slot.mine && slot.waitlistCount > 0)
        l10n.waitlistWaiting(slot.waitlistCount),
      if (slot.bookable == 'package')
        l10n.inYourPackage
      else if (slot.dropInPrice != null && !slot.isBooked)
        l10n.dropInPrice(formatAmount(slot.dropInPrice!)),
    ].join(' · ');
    final onWaitlist = slot.isWaiting || slot.hasHeldSpot;
    final dimmed = slot.isFull && !slot.isBooked && !slot.mine && !onWaitlist && !slot.waitlistJoinable;
    final trailing = ClassSlotAction(
      slot: slot,
      onBook: onBook,
      onCancel: onCancel,
      onJoinWaitlist: onJoinWaitlist,
      onLeaveWaitlist: onLeaveWaitlist,
    );

    // Book, spinner, Booked: each fades in where the last one was.
    final action = FadeOnChange(
      value: (slot.isBooked, slot.mine, slot.hasHeldSpot, slot.isWaiting),
      child: BusySwap(busy: busy, size: 24, child: trailing),
    );

    final clock = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: AppDates.clock(context, slot.startAt),
            style: ScoreText.time.copyWith(color: r.ink),
          ),
          TextSpan(
            text: ' ${AppDates.dayPeriod(context, slot.startAt)}',
            style: text.labelSmall?.copyWith(color: r.muted, letterSpacing: 0, fontWeight: FontWeight.w700),
          ),
        ],
      ),
      maxLines: 1,
    );
    final length = minutes > 0
        ? Text(
            l10n.minutesShort(minutes),
            style: text.labelSmall?.copyWith(color: r.muted, letterSpacing: 0, fontWeight: FontWeight.w600),
          )
        : null;
    // Large text: time on its own line, then the class, then the action, so nothing is squeezed.
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    // The class photo, or its icon; null when the gym shows the plain schedule.
    Widget? picture(double photoWidth, double photoHeight) {
      if (slot.look == 'plain') return null;
      final icon = Icon(classIconFor(slot), size: 20, color: r.primaryInk);
      if (slot.look == 'icons' || slot.image == null) return icon;
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: AppImage(slot.image!, width: photoWidth, height: photoHeight, excludeFromSemantics: true, fallback: icon),
      );
    }

    // Normal layout: the picture sits under the time, so a long class name keeps its whole width.
    final timePicture = big ? null : picture(72, 44);
    final Widget time = big
        ? Wrap(spacing: AppSpace.s8, crossAxisAlignment: WrapCrossAlignment.center, children: [clock, ?length])
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              clock,
              if (length != null) ...[const SizedBox(height: AppSpace.s2), length],
              if (timePicture != null) ...[const SizedBox(height: AppSpace.s8), timePicture],
            ],
          );
    final namePicture = big ? picture(32, 32) : null;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (namePicture != null) ...[namePicture, const SizedBox(width: AppSpace.s8)],
            Flexible(child: Text(slot.name, style: text.titleSmall)),
          ],
        ),
        if (who.isNotEmpty)
          Row(
            children: [
              if (slot.look == 'pictures' && slot.coachPhoto != null) ...[
                ClipOval(
                  child: AppImage(
                    slot.coachPhoto!,
                    width: 20,
                    height: 20,
                    excludeFromSemantics: true,
                    fallback: const SizedBox.square(dimension: 20),
                  ),
                ),
                const SizedBox(width: AppSpace.s4),
              ],
              Flexible(
                child: Text(who, style: text.bodySmall?.copyWith(color: r.muted)),
              ),
            ],
          ),
        if (terms.isNotEmpty) Text(terms, style: text.bodySmall?.copyWith(color: r.muted)),
        // The member's waitlist state sits with the class details, where it has room to read.
        if (slot.hasHeldSpot) ...[
          const SizedBox(height: AppSpace.s4),
          _HoldCountdown(until: slot.reservationExpiresAt!, onExpired: onHoldExpired),
        ] else if (slot.isWaiting) ...[
          const SizedBox(height: AppSpace.s4),
          StatusChip(
            label: l10n.waitlistPosition(slot.waitlistPosition ?? 1),
            tone: Tone.warning,
            icon: Icons.hourglass_top,
          ),
        ],
      ],
    );

    return Opacity(
      opacity: dimmed ? .6 : 1,
      child: Material(
        color: r.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: r.border),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Semantics(
            onTapHint: onTap == null ? null : l10n.classDetailsHint,
            child: Padding(
              // + the hairline: a decorated border used to inset the content by its width.
              padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16 + 1, vertical: AppSpace.s12 + 1),
              child: big
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        time,
                        const SizedBox(height: AppSpace.s8),
                        details,
                        const SizedBox(height: AppSpace.s8),
                        action,
                      ],
                    )
                  : Row(
                      children: [
                        SizedBox(width: 72, child: time),
                        const SizedBox(width: AppSpace.s12),
                        Expanded(child: details),
                        const SizedBox(width: AppSpace.s8),
                        // A long label ("Cancel booking" in big fonts) wraps instead of pushing the row wide.
                        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 136), child: action),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A picture for a class from words in its name or category; a dumbbell when none match.
/// Icons the gym can choose for a class. Keys match Backend/src/utils/classIcons.js.
const classIcons = <String, IconData>{
  'strength': Icons.fitness_center_rounded,
  'cycling': Icons.directions_bike_rounded,
  'yoga': Icons.self_improvement_rounded,
  'boxing': Icons.sports_mma_rounded,
  'swimming': Icons.pool_rounded,
  'dance': Icons.music_note_rounded,
  'running': Icons.directions_run_rounded,
  'pilates': Icons.accessibility_new_rounded,
  'kids': Icons.child_care_rounded,
  'cardio': Icons.favorite_rounded,
  'hiit': Icons.bolt_rounded,
  'sports': Icons.sports_soccer_rounded,
};

/// The gym's chosen icon, else one picked from the class name.
IconData classIconFor(ScheduleSlot slot) => classIcons[slot.icon] ?? classIcon(slot.name, slot.category);

/// Picks an icon from the class name. The dashboard previews "Automatic" with the same words
/// (Frontend/src/lib/classIcons.js): change both together.
IconData classIcon(String name, String? category) {
  final t = '$name ${category ?? ''}'.toLowerCase();
  bool has(List<String> words) => words.any(t.contains);
  if (has(['spin', 'cycl', 'bike', 'سبين', 'دراج'])) return Icons.directions_bike_rounded;
  if (has(['yoga', 'stretch', 'mobility', 'يوجا', 'يوغا', 'إطالة', 'اطالة'])) return Icons.self_improvement_rounded;
  if (has(['box', 'kick', 'mma', 'muay', 'fight', 'karate', 'بوكس', 'ملاكمة', 'كيك', 'كاراتيه'])) {
    return Icons.sports_mma_rounded;
  }
  if (has(['swim', 'aqua', 'pool', 'سباحة', 'أكوا'])) return Icons.pool_rounded;
  if (has(['zumba', 'dance', 'زومبا', 'رقص'])) return Icons.music_note_rounded;
  if (has(['run', 'cardio', 'hiit', 'tabata', 'جري', 'كارديو'])) return Icons.directions_run_rounded;
  if (has(['pilates', 'core', 'بيلاتس', 'بيلاتيس'])) return Icons.accessibility_new_rounded;
  if (has(['kid', 'junior', 'أطفال', 'اطفال'])) return Icons.child_care_rounded;
  return Icons.fitness_center_rounded;
}

/// What the member can do with a class (Book, Cancel, Join or leave the waitlist, Claim spot) or its state.
/// The same widget sits in the row and in the class details sheet.
class ClassSlotAction extends StatelessWidget {
  const ClassSlotAction({
    super.key,
    required this.slot,
    required this.onBook,
    required this.onCancel,
    this.onJoinWaitlist,
    this.onLeaveWaitlist,
  });
  final ScheduleSlot slot;
  final VoidCallback onBook;
  final VoidCallback onCancel;
  final VoidCallback? onJoinWaitlist;
  final VoidCallback? onLeaveWaitlist;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final leaveButton = TextButton(
      onPressed: onLeaveWaitlist,
      style: TextButton.styleFrom(foregroundColor: r.muted, minimumSize: const Size(48, 48)),
      child: Text(l10n.leaveWaitlist, textAlign: TextAlign.end),
    );

    if (slot.isBooked) {
      final reserved = slot.bookingStatus == 'reserved';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusChip(
            label: reserved
                ? l10n.bookedPayAtGym
                : slot.isPaidBooking
                ? l10n.bookedPaid
                : l10n.bookedLabel,
            tone: reserved ? Tone.warning : Tone.success,
            icon: reserved ? null : Icons.check,
          ),
          if (!slot.isPaidBooking)
            TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(foregroundColor: r.error, minimumSize: const Size(48, 48)),
              child: Text(l10n.cancelBooking, textAlign: TextAlign.end),
            ),
        ],
      );
    } else if (slot.mine) {
      return StatusChip(label: l10n.youreIn, tone: Tone.success, icon: Icons.check);
    } else if (slot.hasHeldSpot) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            onPressed: slot.bookable != null ? onBook : null,
            style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
            child: Text(l10n.claimSpot, textAlign: TextAlign.center),
          ),
          leaveButton,
        ],
      );
    } else if (slot.isWaiting) {
      return leaveButton;
    } else if (slot.isFull && slot.waitlistJoinable && onJoinWaitlist != null) {
      return OutlinedButton(
        onPressed: onJoinWaitlist,
        style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48)),
        child: Text(l10n.joinWaitlist, textAlign: TextAlign.center),
      );
    } else if (slot.isFull) {
      return StatusChip(label: l10n.classFull);
    } else if (slot.bookable != null) {
      return PressScale(
        builder: (context, states) => FilledButton.tonal(
          statesController: states,
          onPressed: onBook,
          style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
          child: Text(l10n.bookClass),
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}

/// "Held for you · 12:34", ticking down each second; calls [onExpired] once at zero.
class _HoldCountdown extends StatefulWidget {
  const _HoldCountdown({required this.until, this.onExpired});
  final DateTime until;
  final VoidCallback? onExpired;

  @override
  State<_HoldCountdown> createState() => _HoldCountdownState();
}

class _HoldCountdownState extends State<_HoldCountdown> {
  Timer? _timer;
  bool _fired = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant _HoldCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.until != widget.until) _fired = false;
  }

  void _tick() {
    if (!mounted) return;
    if (!_fired && !widget.until.isAfter(clock.now())) {
      _fired = true;
      widget.onExpired?.call();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String _format(Duration left) {
    final s = left.isNegative ? 0 : left.inSeconds;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = (s % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$sec' : '$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.until.difference(clock.now());
    return StatusChip(label: context.l10n.spotHeldFor(_format(left)), tone: Tone.success, icon: Icons.timer_outlined);
  }
}
