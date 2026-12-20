import 'package:clock/clock.dart';
import 'package:flutter/material.dart';

import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../models/member_actions.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../widgets/action_feedback.dart';
import '../ui/ui.dart';
import '../widgets/catalog_widgets.dart';
import '../widgets/order_progress.dart';
import '../widgets/reload_on_show.dart';
import 'card_pay_screen.dart';
import 'instapay_pay_screen.dart';

/// Shared load / refresh / error frame for the three lists below.
class _Loader<T> extends StatefulWidget {
  const _Loader({super.key, required this.load, required this.builder});
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;

  @override
  State<_Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<_Loader<T>> with ReloadOnShow {
  T? _data;
  bool _failed = false;

  @override
  Future<void> reload() async {
    try {
      final data = await widget.load();
      if (mounted) {
        setState(() {
          _data = data;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null) {
      return RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          children: [
            if (_failed)
              EmptyState(
                icon: Icons.cloud_off_outlined,
                message: context.l10n.loadFailed,
                actionLabel: context.l10n.tryAgain,
                onAction: reload,
              )
            else
              const Padding(padding: EdgeInsetsDirectional.all(AppSpace.gutter), child: SkeletonList()),
          ],
        ),
      );
    }
    return RefreshIndicator(onRefresh: reload, child: FadeIn(child: widget.builder(context, data, reload)));
  }
}

const _listPadding = EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.s24);

/// Cards in a list, with the gap the design system uses between them.
Widget _spaced(Widget card) => Padding(
  padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s12),
  child: card,
);

// ---------------------------------------------------------------- bookings

class MyBookingsView extends StatelessWidget {
  const MyBookingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.read(context);
    return _Loader<MyBookings>(
      load: session.myBookings,
      builder: (context, data, reload) {
        final l10n = context.l10n;
        if (data.upcoming.isEmpty && data.past.isEmpty) {
          return ListView(
            children: [EmptyState(key: TourKeys.of('bookingsEmpty'), icon: Icons.event_busy_outlined, message: l10n.noBookings)],
          );
        }
        return ListView(
          padding: _listPadding,
          children: [
            if (data.upcoming.isNotEmpty) ...[
              SectionHeader(l10n.upcomingLabel),
              for (final (i, b) in data.upcoming.indexed)
                ClosingRow(
                  key: ValueKey('upcoming-${b.id}'),
                  builder: (context, close) => _spaced(
                    _BookingCard(
                      key: i == 0 ? TourKeys.of('bookingsFirst') : null,
                      booking: b,
                      onChanged: reload,
                      onCancelled: close,
                    ),
                  ),
                ),
            ],
            if (data.past.isNotEmpty) ...[
              SectionHeader(l10n.pastLabel),
              for (final (i, b) in data.past.indexed)
                _spaced(_BookingCard(key: i == 0 ? TourKeys.of('bookingsPastFirst') : null, booking: b, onChanged: reload)),
            ],
          ],
        );
      },
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({super.key, required this.booking, required this.onChanged, this.onCancelled});
  final MyBooking booking;
  final Future<void> Function() onChanged;

  /// Closes the card before the list reloads without it.
  final Future<void> Function()? onCancelled;

  Future<void> _cancel(BuildContext context) async {
    final l10n = context.l10n;
    final session = SessionScope.read(context);
    final ok = await confirmAction(
      context,
      title: l10n.cancelBookingConfirm,
      body: '${booking.name} · ${AppDates.dateTime(context, booking.startAt)}',
      confirmLabel: l10n.cancelBooking,
      cancelLabel: l10n.keepIt,
    );
    if (!ok || !context.mounted) return;
    try {
      await session.cancelBooking(booking.id);
      if (context.mounted) showActionSnack(context, l10n.bookingCancelled);
      await onCancelled?.call();
    } catch (e) {
      if (context.mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    }
    await onChanged();
  }

  /// A card drop-in not paid yet: open the payment page for its order.
  Future<void> _pay(BuildContext context) async {
    final session = SessionScope.read(context);
    try {
      final order = await session.order(booking.order!.id);
      if (!context.mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => CardPayScreen(order: order)));
    } catch (e) {
      if (context.mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    }
    await onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final awaitingCard = booking.isActive && (booking.order?.awaitingCard ?? false);
    final (label, tone) = switch (booking.status) {
      'reserved' when awaitingCard => (l10n.bookingPayByCard, Tone.warning),
      'confirmed' when booking.isPaid => (l10n.bookedPaid, Tone.success),
      'reserved' => (l10n.bookedPayAtGym, Tone.warning),
      'confirmed' => (l10n.bookedLabel, Tone.success),
      'attended' => (l10n.bookingAttended, Tone.success),
      'no_show' => (l10n.bookingMissed, Tone.error),
      _ => (l10n.bookingCancelledStatus, Tone.neutral),
    };
    final order = booking.order;
    final muted = text.bodySmall?.copyWith(color: FormaRoles.of(context).muted);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(booking.name, style: text.titleSmall)),
              const SizedBox(width: AppSpace.s8),
              StatusChip(label: label, tone: tone),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          Text(AppDates.dateTime(context, booking.startAt), style: text.bodyMedium),
          Text(booking.isDropIn ? l10n.classDropIn(booking.name) : l10n.inYourPackage, style: muted),
          if (order != null && booking.isActive) ...[
            const SizedBox(height: AppSpace.s4),
            Row(
              children: [
                Expanded(child: Text(l10n.orderNumber(order.orderNo), style: muted)),
                PriceText(order.amount),
              ],
            ),
          ],
          if (booking.isActive && booking.isPaid) ...[
            const SizedBox(height: AppSpace.s4),
            // Paid classes are refunded by the gym, so the member contacts them to cancel.
            Text(l10n.paidClassCancelHint, style: muted),
          ] else if (booking.isActive) ...[
            const SizedBox(height: AppSpace.s4),
            Text(l10n.cancelUntil(SessionScope.of(context).appConfig.cancelCutoffHours), style: muted),
            _Actions(
              children: [
                TextButton(
                  onPressed: () => _cancel(context),
                  style: TextButton.styleFrom(foregroundColor: FormaRoles.of(context).error),
                  child: Text(l10n.cancelBooking),
                ),
                if (awaitingCard) FilledButton.tonal(onPressed: () => _pay(context), child: Text(l10n.payNow)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- orders

class MyOrdersView extends StatelessWidget {
  const MyOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.read(context);
    return _Loader<List<MyOrder>>(
      load: session.myOrders,
      builder: (context, orders, reload) {
        if (orders.isEmpty) {
          return ListView(
            children: [
              EmptyState(key: TourKeys.of('ordersEmpty'), icon: Icons.receipt_long_outlined, message: context.l10n.noOrders),
            ],
          );
        }
        return ListView(
          padding: _listPadding.add(const EdgeInsetsDirectional.only(top: AppSpace.s16)),
          children: [
            for (final (i, o) in orders.indexed)
              _spaced(_OrderCard(key: i == 0 ? TourKeys.of('ordersFirst') : null, order: o, onChanged: reload)),
          ],
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({super.key, required this.order, required this.onChanged});
  final MyOrder order;
  final Future<void> Function() onChanged;

  Future<void> _cancel(BuildContext context) async {
    final l10n = context.l10n;
    final session = SessionScope.read(context);
    final ok = await confirmAction(
      context,
      title: l10n.cancelOrderConfirm,
      body: '${l10n.orderNumber(order.orderNo)} · ${order.itemName}',
      confirmLabel: l10n.cancelOrder,
      cancelLabel: l10n.keepIt,
    );
    if (!ok || !context.mounted) return;
    try {
      await session.cancelOrder(order.id);
      if (context.mounted) showActionSnack(context, l10n.orderCancelled);
    } catch (e) {
      if (context.mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    }
    await onChanged();
  }

  Future<void> _openPayment(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => order.isOnline ? CardPayScreen(order: order) : InstapayPayScreen(order: order),
      ),
    );
    await onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final (label, tone) = switch (order.status) {
      'pending_payment' when order.isInstapay => (l10n.orderStatusSendProof, Tone.warning),
      'pending_payment' when order.isOnline => (l10n.orderStatusPayByCard, Tone.warning),
      'paid' when order.isOnline => (l10n.orderStatusPaidCard, Tone.success),
      'refunded' => (l10n.orderStatusRefunded, Tone.neutral),
      'pending_payment' => (l10n.orderStatusPending, Tone.warning),
      'awaiting_verification' => (l10n.orderStatusChecking, Tone.info),
      'paid' => (l10n.orderStatusPaid, Tone.success),
      'fulfilled' => (l10n.orderStatusDone, Tone.success),
      'expired' => (l10n.orderStatusExpired, Tone.neutral),
      _ => (l10n.orderStatusCancelled, Tone.neutral),
    };
    final title = order.isPackage ? order.itemName : l10n.classDropIn(order.itemName);
    final r = FormaRoles.of(context);
    final muted = text.bodySmall?.copyWith(color: r.muted);
    final error = text.bodySmall?.copyWith(color: r.error, fontWeight: FontWeight.w600);
    // At the gym or by InstaPay the member quotes the number, so it is big while open.
    final showCode = order.isOpen && !order.isOnline;
    final stepper = orderStepperFor(context, order);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(title, style: text.titleSmall)),
              const SizedBox(width: AppSpace.s8),
              StatusChip(label: label, tone: tone),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          Row(
            children: [
              Expanded(child: Text(showCode ? '' : l10n.orderNumber(order.orderNo), style: muted)),
              PriceText(order.amount),
            ],
          ),
          if (showCode) ...[
            const SizedBox(height: AppSpace.s8),
            OrderCode(orderNo: order.orderNo, onCopied: () => showActionSnack(context, l10n.copiedLabel)),
          ],
          if (stepper != null) ...[const SizedBox(height: AppSpace.s16), stepper, const SizedBox(height: AppSpace.s4)],
          if (order.slotStartAt != null) Text(AppDates.dateTime(context, order.slotStartAt!), style: text.bodyMedium),
          if (order.isOpen && order.expiresAt != null)
            Text(
              order.isInstapay
                  ? l10n.proofDueBy(AppDates.dateTime(context, order.expiresAt!))
                  : order.isOnline
                  ? l10n.cardHeldUntil(AppDates.dateTime(context, order.expiresAt!))
                  : l10n.orderHeldUntil(AppDates.dateTime(context, order.expiresAt!)),
              style: muted,
            ),
          if (order.needsCardPayment && order.cardFailure != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
              child: Text(l10n.cardDeclined(order.cardFailure!), style: error),
            ),
          if (order.needsGym)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
              child: Text(l10n.cardPaidNeedsGym, style: muted),
            ),
          if (order.isOnline && order.isPaid && order.cardLast4 != null)
            Text(l10n.cardEnding(order.cardLast4!), style: muted),
          if (order.needsProof && order.rejectionReason != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
              child: Text(l10n.proofRejected(order.rejectionReason!), style: error),
            ),
          if (!order.isOpen) Text(AppDates.date(context, order.createdAt), style: muted),
          if (order.isOpen || (order.isInstapay && order.isInProgress))
            _Actions(
              children: [
                if (order.isOpen)
                  TextButton(
                    onPressed: () => _cancel(context),
                    style: TextButton.styleFrom(foregroundColor: r.error),
                    child: Text(l10n.cancelOrder),
                  ),
                if (order.isInstapay && order.isInProgress)
                  FilledButton.tonal(
                    onPressed: () => _openPayment(context),
                    child: Text(order.needsProof ? l10n.sendScreenshot : l10n.viewPayment),
                  ),
                if (order.needsCardPayment)
                  FilledButton.tonal(onPressed: () => _openPayment(context), child: Text(l10n.payNow)),
              ],
            ),
        ],
      ),
    );
  }
}

/// End-aligned row of actions under a card.
class _Actions extends StatelessWidget {
  const _Actions({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(top: AppSpace.s8),
    child: Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Wrap(spacing: AppSpace.s8, runSpacing: AppSpace.s4, children: children),
    ),
  );
}

// ---------------------------------------------------------------- requests

class MyRequestsView extends StatelessWidget {
  const MyRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.read(context);
    return _Loader<MyRequests>(
      load: session.myRequests,
      builder: (context, data, reload) {
        final l10n = context.l10n;
        final freeze = data.freeze;
        final freezeWaiting = data.hasPending('freeze');
        final ptWaiting = data.hasPending('pt_session');
        final muted = Theme.of(context).textTheme.bodySmall?.copyWith(color: FormaRoles.of(context).muted);
        final canFreeze = freeze.canFreeze && !freezeWaiting;
        return ListView(
          padding: _listPadding.add(const EdgeInsetsDirectional.only(top: AppSpace.s16)),
          children: [
            ListGroup(
              children: [
                ListRow(
                  key: TourKeys.of('requestFreeze'),
                  icon: Icons.ac_unit,
                  title: l10n.askFreeze,
                  subtitle: freeze.hasPackage ? l10n.freezeDaysLeft(freeze.daysLeft) : l10n.needPackageToFreeze,
                  titleColor: canFreeze ? null : FormaRoles.of(context).subtle,
                  onTap: canFreeze ? () => _askFreeze(context, freeze, reload) : null,
                ),
                ListRow(
                  key: TourKeys.of('requestPt'),
                  icon: Icons.fitness_center,
                  title: l10n.askPt,
                  titleColor: ptWaiting ? FormaRoles.of(context).subtle : null,
                  onTap: ptWaiting ? null : () => _askPt(context, reload),
                ),
              ],
            ),
            if (freezeWaiting || ptWaiting)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s4, AppSpace.s8, AppSpace.s4, 0),
                child: Text(l10n.requestWaiting, style: muted),
              ),
            if (data.requests.isEmpty)
              EmptyState(key: TourKeys.of('requestsEmpty'), icon: Icons.inbox_outlined, message: l10n.noRequests)
            else ...[
              SectionHeader(l10n.tabRequests),
              for (final (i, r) in data.requests.indexed)
                _spaced(_RequestCard(key: i == 0 ? TourKeys.of('requestsFirst') : null, request: r, onChanged: reload)),
            ],
          ],
        );
      },
    );
  }

  Future<void> _askFreeze(BuildContext context, FreezeAllowance freeze, Future<void> Function() reload) async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FreezeForm(allowance: freeze),
    );
    if (sent == true && context.mounted) {
      showActionSnack(context, context.l10n.requestSent);
      await reload();
    }
  }

  Future<void> _askPt(BuildContext context, Future<void> Function() reload) async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _PtForm(),
    );
    if (sent == true && context.mounted) {
      showActionSnack(context, context.l10n.requestSent);
      await reload();
    }
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({super.key, required this.request, required this.onChanged});
  final MyRequest request;
  final Future<void> Function() onChanged;

  Future<void> _cancel(BuildContext context) async {
    final l10n = context.l10n;
    final session = SessionScope.read(context);
    final ok = await confirmAction(
      context,
      title: '${l10n.cancelRequest}?',
      confirmLabel: l10n.cancelRequest,
      cancelLabel: l10n.keepIt,
    );
    if (!ok || !context.mounted) return;
    try {
      await session.cancelRequest(request.id);
    } catch (e) {
      if (context.mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    }
    await onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final (label, tone) = switch (request.status) {
      'pending' => (l10n.requestPending, Tone.warning),
      'approved' => (l10n.requestApproved, Tone.success),
      'denied' => (l10n.requestDeclined, Tone.error),
      _ => (l10n.requestCancelled, Tone.neutral),
    };
    final title = request.isFreeze && request.freezeStart != null
        ? l10n.requestFreezeTitle(request.freezeDays ?? 0, AppDates.date(context, request.freezeStart!))
        : l10n.requestPtTitle;
    final muted = text.bodySmall?.copyWith(color: FormaRoles.of(context).muted);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(title, style: text.titleSmall)),
              const SizedBox(width: AppSpace.s8),
              StatusChip(label: label, tone: tone),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          if (request.preferredTime != null) Text(request.preferredTime!, style: text.bodyMedium),
          if (request.note != null) Text(request.note!, style: muted),
          if (request.staffNote != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpace.s4),
              child: Text(
                l10n.gymReply(request.staffNote!),
                style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          Text(AppDates.date(context, request.createdAt), style: muted),
          if (request.isPending)
            _Actions(
              children: [
                TextButton(
                  onPressed: () => _cancel(context),
                  style: TextButton.styleFrom(foregroundColor: FormaRoles.of(context).error),
                  child: Text(l10n.cancelRequest),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Bottom sheet frame with the keyboard inset.
Widget _sheet(BuildContext context, List<Widget> children) => Padding(
  padding: EdgeInsetsDirectional.fromSTEB(AppSpace.s20, AppSpace.s20, AppSpace.s20, AppSpace.s20 + MediaQuery.viewInsetsOf(context).bottom),
  child: SingleChildScrollView(
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  ),
);

class _FreezeForm extends StatefulWidget {
  const _FreezeForm({required this.allowance});
  final FreezeAllowance allowance;

  @override
  State<_FreezeForm> createState() => _FreezeFormState();
}

class _FreezeFormState extends State<_FreezeForm> {
  late DateTime _start;
  late int _days;
  final _note = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    final now = clock.now();
    _start = DateTime(now.year, now.month, now.day);
    _days = widget.allowance.daysLeft.clamp(1, 7);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = clock.now();
    final first = DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: first,
      lastDate: first.add(Duration(days: widget.allowance.maxStartDays)),
    );
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    try {
      await SessionScope.read(context).requestFreeze(startDate: _isoDate(_start), days: _days, note: _note.text.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        showActionSnack(context, actionErrorText(context, e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final max = widget.allowance.daysLeft;
    return _sheet(context, [
      Text(l10n.askFreeze, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      Text(l10n.freezeDaysLeft(max), style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 16),
      ListTile(
        contentPadding: EdgeInsetsDirectional.zero,
        leading: const Icon(Icons.event_outlined),
        title: Text(l10n.freezeStartLabel),
        subtitle: Text(AppDates.date(context, _start)),
        onTap: _pickDate,
      ),
      Row(
        children: [
          Expanded(
            child: Text(l10n.freezeDaysLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          IconButton(
            onPressed: _days > 1 ? () => setState(() => _days--) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('$_days', style: Theme.of(context).textTheme.titleMedium),
          IconButton(
            onPressed: _days < max ? () => setState(() => _days++) : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _note,
        maxLength: 300,
        decoration: InputDecoration(labelText: l10n.noteOptional),
      ),
      const SizedBox(height: 8),
      FilledButton(onPressed: _sending ? null : _send, child: Text(l10n.sendRequest)),
    ]);
  }
}

class _PtForm extends StatefulWidget {
  const _PtForm();

  @override
  State<_PtForm> createState() => _PtFormState();
}

class _PtFormState extends State<_PtForm> {
  final _time = TextEditingController();
  final _note = TextEditingController();
  bool _sending = false;
  bool _missing = false;

  @override
  void dispose() {
    _time.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final time = _time.text.trim();
    final note = _note.text.trim();
    if (time.isEmpty && note.isEmpty) {
      setState(() => _missing = true);
      return;
    }
    setState(() => _sending = true);
    try {
      await SessionScope.read(context).requestPtSession(preferredTime: time, note: note);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        showActionSnack(context, actionErrorText(context, e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _sheet(context, [
      Text(l10n.askPt, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 16),
      TextField(
        controller: _time,
        maxLength: 120,
        decoration: InputDecoration(
          labelText: l10n.ptPreferredTime,
          hintText: l10n.ptPreferredHint,
          errorText: _missing ? l10n.ptDetailsRequired : null,
        ),
      ),
      TextField(
        controller: _note,
        maxLength: 300,
        decoration: InputDecoration(labelText: l10n.noteOptional),
      ),
      const SizedBox(height: 8),
      FilledButton(onPressed: _sending ? null : _send, child: Text(l10n.sendRequest)),
    ]);
  }
}
