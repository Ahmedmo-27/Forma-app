import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/coaching.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';

/// The coach's note on one workout. Notes only: the member can't reply (no chat in Forma).
class CoachNoteCard extends StatelessWidget {
  const CoachNoteCard({super.key, required this.note, this.heading});

  final CoachNote note;

  /// What the note is about, such as the workout's name and day. Optional.
  final String? heading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final at = note.at;
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.sports_outlined, color: r.primaryInk, size: 22),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    note.coachName.isEmpty ? l10n.coachNoteFromCoach : l10n.coachNoteFrom(note.coachName),
                    if (heading != null && heading!.isNotEmpty) heading!,
                    if (at != null) AppDates.date(context, at),
                  ].join(' · '),
                  style: text.labelMedium?.copyWith(color: r.muted),
                ),
                const SizedBox(height: AppSpace.s4),
                Text(note.text, style: text.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
