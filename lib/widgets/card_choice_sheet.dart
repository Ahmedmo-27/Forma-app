import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../l10n/l10n.dart';
import '../models/card_checkin.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import 'action_feedback.dart';

/// Asks the member what a card tap was for (a booked class, PT or open gym)
/// and records it. Opened from the CHECKIN_CHOICE push or, on launch, for a
/// tap still waiting. Returns true when the check-in was recorded.
Future<bool> showCardChoiceSheet(BuildContext context, CardCheckInChoice choice) async {
  final done = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CardChoiceSheet(choice: choice),
  );
  return done == true;
}

/// Loads the member's waiting card taps and asks about the newest one.
/// Quiet when there is none or the request fails.
Future<void> promptPendingCardChoice(BuildContext context) async {
  final session = SessionScope.read(context);
  if (session.appConfig.isGuest) return;
  List<CardCheckInChoice> pending;
  try {
    pending = await session.pendingCardChoices();
  } catch (_) {
    return;
  }
  final open = pending.where((c) => c.isOpen).toList();
  if (open.isEmpty || !context.mounted) return;
  await showCardChoiceSheet(context, open.first);
}

class _CardChoiceSheet extends StatefulWidget {
  const _CardChoiceSheet({required this.choice});
  final CardCheckInChoice choice;

  @override
  State<_CardChoiceSheet> createState() => _CardChoiceSheetState();
}

class _CardChoiceSheetState extends State<_CardChoiceSheet> {
  String? _busyKey;
  String? _error;

  Future<void> _pick(CardCheckInOption option) async {
    setState(() {
      _busyKey = option.key;
      _error = null;
    });
    final session = SessionScope.read(context);
    final l10n = context.l10n;
    try {
      await session.resolveCardChoice(widget.choice.id, option.key);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.of(context).pop(true);
      messenger?.showSnackBar(SnackBar(content: Text(l10n.cardChoiceDone), behavior: SnackBarBehavior.floating));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busyKey = null;
        _error = e.code == 'ENTRY_NOT_OPEN' ? l10n.cardChoiceExpired : actionErrorText(context, e);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busyKey = null;
        _error = actionErrorText(context, e);
      });
    }
  }

  IconData _icon(String type) => switch (type) {
        'CLASS' => Icons.event_available,
        'PT' => Icons.sports_gymnastics,
        _ => Icons.fitness_center,
      };

  String _subtitle(BuildContext context, CardCheckInOption o) {
    final l10n = context.l10n;
    return switch (o.type) {
      'CLASS' => o.startAt == null ? l10n.cardChoiceClass : '${l10n.cardChoiceClass} · ${AppDates.time(context, o.startAt!)}',
      'PT' => l10n.cardChoicePt,
      _ => l10n.cardChoiceOpenGym,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final roles = FormaRoles.of(context);
    final where = widget.choice.locationName;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.cardChoiceTitle, style: text.titleLarge),
            const SizedBox(height: AppSpace.s4),
            Text(
              where.isEmpty ? l10n.cardChoiceBody : l10n.cardChoiceBodyAt(where),
              style: text.bodyMedium?.copyWith(color: roles.muted),
            ),
            const SizedBox(height: AppSpace.s16),
            for (final option in widget.choice.options)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: Icon(_icon(option.type)),
                    title: Text(option.title.isEmpty ? _subtitle(context, option) : option.title),
                    subtitle: Text(_subtitle(context, option)),
                    trailing: _busyKey == option.key
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.chevron_right),
                    enabled: _busyKey == null,
                    onTap: () => _pick(option),
                  ),
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: AppSpace.s8),
              Text(_error!, style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: AppSpace.s8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _busyKey == null ? () => Navigator.of(context).pop(false) : null,
                child: Text(l10n.cardChoiceLater),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
