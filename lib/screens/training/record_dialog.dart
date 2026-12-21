import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/training.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_type.dart';
import '../../theme/forma_roles.dart';
import 'training_text.dart';

/// The moment after a workout that beat an earlier best: a trophy, and each exercise's new and old set.
class RecordDialog extends StatelessWidget {
  const RecordDialog({super.key, required this.records});

  // A medal is gold in every gym and mode; the theme's amber is brown on light screens.
  static const _gold = Color(0xFFF5B731); // literal-ok: medal gold
  static const _onGold = Color(0xFF3D2600); // literal-ok: on medal gold

  final List<NewRecord> records;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      scrollable: true,
      backgroundColor: r.warningContainer,
      icon: CircleAvatar(
        radius: AppSpace.s32,
        backgroundColor: _gold,
        child: const Icon(Icons.emoji_events_rounded, size: AppSpace.s32, color: _onGold),
      ),
      title: Text(
        records.length == 1 ? l10n.trainingTipRecordTitle : l10n.renewRecords(records.length),
        textAlign: TextAlign.center,
        style: text.headlineSmall?.copyWith(color: r.onWarningContainer, fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, rec) in records.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpace.s20),
            Text(
              rec.exercise.name.of(l10n.localeName),
              textAlign: TextAlign.center,
              style: text.titleSmall?.copyWith(color: r.onWarningContainer),
            ),
            const SizedBox(height: AppSpace.s4),
            // One line, also in Arabic and with large text.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                setText(l10n, rec.exercise.trackingType, rec.set),
                style: ScoreText.stat.copyWith(color: r.onWarningContainer),
              ),
            ),
            const SizedBox(height: AppSpace.s4),
            Text(
              l10n.recordBefore(setText(l10n, rec.exercise.trackingType, rec.before)),
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: r.onWarningContainer),
            ),
          ],
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(l10n.tourDone))],
    );
  }
}
