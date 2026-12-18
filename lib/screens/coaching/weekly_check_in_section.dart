import 'package:flutter/material.dart';

import '../../core/coaching_api.dart';
import '../../l10n/l10n.dart';
import '../../models/training.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import '../../widgets/coach_note_card.dart';

/// My coach → weekly check-in (PT only): energy, sleep and stress 1-5, optional weight, one comment. Sending again in
/// the same week updates it; the coach's note stays. Last week's coach note shows below.
class WeeklyCheckInSection extends StatefulWidget {
  const WeeklyCheckInSection({super.key, this.headerKey, required this.api, required this.data, required this.onChanged});

  /// On the section title, for tours.
  final Key? headerKey;

  final CoachingApi api;
  final WeeklyCheckInList data;
  final Future<void> Function() onChanged;

  @override
  State<WeeklyCheckInSection> createState() => _WeeklyCheckInSectionState();
}

class _WeeklyCheckInSectionState extends State<WeeklyCheckInSection> {
  late int _energy, _sleep, _stress;
  late final TextEditingController _weight, _comment;
  bool _editing = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final c = widget.data.current;
    _energy = c?.energy ?? 3;
    _sleep = c?.sleep ?? 3;
    _stress = c?.stress ?? 3;
    _weight = TextEditingController(text: c?.weightKg?.toString() ?? '');
    _comment = TextEditingController(text: c?.comment ?? '');
    _editing = c == null;
  }

  @override
  void dispose() {
    _weight.dispose();
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final weightText = _weight.text.trim().replaceAll(',', '.');
    final weight = weightText.isEmpty ? null : double.tryParse(weightText);
    if (weightText.isNotEmpty && (weight == null || weight < 20 || weight > 400)) {
      showActionSnack(context, l10n.checkInWeightInvalid, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.api.sendWeeklyCheckIn(energy: _energy, sleep: _sleep, stress: _stress, weightKg: weight, comment: _comment.text.trim());
      if (!mounted) return;
      showActionSnack(context, l10n.checkInSent);
      setState(() => _editing = false);
      await widget.onChanged();
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _scale(String label, int value, ValueChanged<int> onChanged) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.labelLarge),
          const SizedBox(height: AppSpace.s4),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [for (var i = 1; i <= 5; i++) ButtonSegment(value: i, label: Text('$i'))],
            selected: {value},
            onSelectionChanged: _busy ? null : (s) => setState(() => onChanged(s.first)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final d = widget.data;
    final current = d.current;
    // The latest coach note on an earlier week, so the member sees the answer to last week's check-in.
    final lastAnswer = d.recent.where((c) => c.weekKey != d.weekKey && c.feedback != null).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.checkInTitle, key: widget.headerKey),
        if (!d.activePt)
          AppAlert(tone: Tone.neutral, icon: Icons.info_outline, message: l10n.checkInNeedsPt)
        else
          SurfaceCard(
            child: _editing || current == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.checkInHint, style: text.bodySmall?.copyWith(color: r.muted)),
                      const SizedBox(height: AppSpace.s8),
                      _scale(l10n.checkInEnergy, _energy, (v) => _energy = v),
                      _scale(l10n.checkInSleep, _sleep, (v) => _sleep = v),
                      _scale(l10n.checkInStress, _stress, (v) => _stress = v),
                      TextField(
                        controller: _weight,
                        enabled: !_busy,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: l10n.checkInWeight),
                      ),
                      const SizedBox(height: AppSpace.s8),
                      TextField(
                        controller: _comment,
                        enabled: !_busy,
                        maxLength: 300,
                        maxLines: 3,
                        minLines: 1,
                        decoration: InputDecoration(labelText: l10n.checkInComment),
                      ),
                      FilledButton(onPressed: _busy ? null : _send, child: Text(current == null ? l10n.checkInSend : l10n.checkInUpdate)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.checkInDone, style: text.titleSmall),
                      const SizedBox(height: AppSpace.s4),
                      Text(
                        [
                          '${l10n.checkInEnergy} ${current.energy}/5',
                          '${l10n.checkInSleep} ${current.sleep}/5',
                          '${l10n.checkInStress} ${current.stress}/5',
                          if (current.weightKg != null) '${current.weightKg} kg',
                        ].join(' · '),
                        style: text.bodyMedium?.copyWith(color: r.muted),
                      ),
                      if (current.feedback != null) ...[const SizedBox(height: AppSpace.s8), CoachNoteCard(note: current.feedback!)],
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(onPressed: () => setState(() => _editing = true), child: Text(l10n.checkInEdit)),
                      ),
                    ],
                  ),
          ),
        if (lastAnswer != null) ...[
          const SizedBox(height: AppSpace.s8),
          CoachNoteCard(note: lastAnswer.feedback!, heading: l10n.checkInLastWeek),
        ],
      ],
    );
  }
}
