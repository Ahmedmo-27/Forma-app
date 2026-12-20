import 'package:flutter/material.dart';

import '../../core/coaching_api.dart';
import '../../l10n/l10n.dart';
import '../../models/training.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';

/// My coach → PT sessions: book one of the coach's free times, see and cancel bookings. Booking only holds the time;
/// the session is used when the member checks in at the desk.
class PtBookingSection extends StatefulWidget {
  const PtBookingSection({super.key, this.headerKey, required this.api, required this.data, required this.onChanged});

  /// On the section title, for tours.
  final Key? headerKey;

  final CoachingApi api;
  final PtSessions data;
  final Future<void> Function() onChanged;

  @override
  State<PtBookingSection> createState() => _PtBookingSectionState();
}

class _PtBookingSectionState extends State<PtBookingSection> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      showActionSnack(context, done);
      await widget.onChanged();
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _book(PtTime time) async {
    final l10n = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.ptBookConfirmTitle),
        content: Text(l10n.ptBookConfirm(AppDates.dateTime(context, time.startAt), widget.data.cancelCutoffHours)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.ptBook)),
        ],
      ),
    );
    if (yes == true && mounted) await _run(() => widget.api.bookPtTime(time.id).then((_) => AppHaptics.success()), l10n.ptBooked);
  }

  String _status(PtBookingEntry b) {
    final l10n = context.l10n;
    return switch (b.status) {
      'attended' => l10n.ptStatusAttended,
      'used' => l10n.ptStatusUsed,
      'missed' => l10n.ptStatusMissed,
      _ => l10n.ptStatusBooked,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final d = widget.data;
    final now = DateTime.now();
    final upcoming = d.bookings.where((b) => b.status == 'booked' && b.startAt.isAfter(now)).toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
    final past = d.bookings.where((b) => !upcoming.contains(b)).take(5).toList();
    final days = <String, List<PtTime>>{};
    for (final t in d.times) {
      days.putIfAbsent(AppDates.day(context, t.startAt), () => []).add(t);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.ptSessionsTitle, key: widget.headerKey),
        Text(l10n.ptSessionsLeft(d.sessionsLeft), style: text.bodyMedium?.copyWith(color: r.muted)),
        const SizedBox(height: AppSpace.s8),
        for (final b in upcoming)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
            child: SurfaceCard(
              child: Row(
                children: [
                  Icon(Icons.event_available_outlined, color: r.primaryInk),
                  const SizedBox(width: AppSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppDates.dateTime(context, b.startAt), style: text.titleSmall),
                        Text(
                          b.canCancel ? l10n.ptCancelUntil(d.cancelCutoffHours) : l10n.ptCancelAskCoach,
                          style: text.bodySmall?.copyWith(color: r.muted),
                        ),
                      ],
                    ),
                  ),
                  if (b.canCancel)
                    TextButton(
                      onPressed: _busy ? null : () => _run(() => widget.api.cancelPtBooking(b.id), l10n.ptCancelled),
                      child: Text(l10n.ptCancel),
                    ),
                ],
              ),
            ),
          ),
        if (!d.canBook)
          AppAlert(
            tone: Tone.neutral,
            icon: Icons.info_outline,
            message: d.reason == 'NO_SESSIONS_LEFT' ? l10n.ptAllBooked : l10n.ptBookingNeedsPt,
          )
        else if (d.times.isEmpty)
          AppAlert(tone: Tone.neutral, icon: Icons.event_busy_outlined, message: l10n.ptNoTimes)
        else
          for (final entry in days.entries) ...[
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpace.s8, bottom: AppSpace.s4),
              child: Text(entry.key, style: text.labelLarge),
            ),
            Wrap(
              spacing: AppSpace.s8,
              runSpacing: AppSpace.s8,
              children: [
                for (final t in entry.value)
                  ActionChip(
                    label: Text(AppDates.time(context, t.startAt)),
                    tooltip: t.available ? l10n.ptBook : l10n.ptFull,
                    onPressed: t.available && !_busy ? () => _book(t) : null,
                  ),
              ],
            ),
          ],
        if (past.isNotEmpty) ...[
          const SizedBox(height: AppSpace.s12),
          for (final b in past)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s4),
              child: Row(
                children: [
                  Expanded(child: Text(AppDates.dateTime(context, b.startAt), style: text.bodyMedium)),
                  StatusChip(
                    label: _status(b),
                    tone: switch (b.status) { 'attended' => Tone.success, 'missed' || 'used' => Tone.warning, _ => Tone.neutral },
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
