import 'package:flutter/material.dart';

import '../../config/env.dart';
import '../../core/coaching_api.dart';
import '../../l10n/l10n.dart';
import '../../models/training.dart';
import '../../state/session_scope.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import '../coaching/coaching_screen.dart';

/// What personal training is at this gym: how it works, a sample plan, the coaches, and "I'm interested in PT".
class PtPreviewScreen extends StatefulWidget {
  const PtPreviewScreen({super.key, this.api});

  /// For tests; built from the session otherwise.
  final CoachingApi? api;

  @override
  State<PtPreviewScreen> createState() => _PtPreviewScreenState();
}

class _PtPreviewScreenState extends State<PtPreviewScreen> {
  CoachingApi? _api;
  PtPreview? _data;
  Object? _error;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_api != null) return;
    _api = widget.api ?? coachingApiFor(SessionScope.read(context));
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _api!.ptPreview();
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _ask() async {
    final l10n = context.l10n;
    final ok = await confirmAction(context, title: l10n.ptAskTitle, body: l10n.ptAskBody, confirmLabel: l10n.ptAskConfirm);
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final interest = await _api!.askAboutPt();
      if (!mounted) return;
      setState(() => _data = PtPreview(coaches: _data!.coaches, ownCoachOnly: _data!.ownCoachOnly, interest: interest));
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = _data;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.personalTraining)),
      body: PageWidth(child: RefreshIndicator(
        onRefresh: _load,
        child: FadeIn(
          key: ValueKey(data != null),
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s12, AppSpace.gutter, AppSpace.s32),
            children: [
              if (data == null && _error == null) const SkeletonList(),
              if (_error != null)
                EmptyState(
                  icon: Icons.cloud_off_outlined,
                  message: actionErrorText(context, _error!),
                  actionLabel: l10n.tryAgain,
                  onAction: _load,
                ),
              if (data != null) ...[
                ..._status(data.interest),
                ListGroup(
                  header: l10n.ptHowTitle,
                  children: [
                    ListRow(icon: Icons.assignment_outlined, title: l10n.ptHowPlanTitle, subtitle: l10n.ptHowPlan),
                    ListRow(icon: Icons.sports_outlined, title: l10n.ptHowSessionsTitle, subtitle: l10n.ptHowSessions),
                    ListRow(icon: Icons.insights_outlined, title: l10n.ptHowFollowTitle, subtitle: l10n.ptHowFollow),
                  ],
                ),
                ListGroup(
                  header: l10n.ptSampleTitle,
                  children: [
                    for (final (name, sets) in [
                      (l10n.ptSampleSquat, l10n.ptSampleSquatSets),
                      (l10n.ptSampleBench, l10n.ptSampleBenchSets),
                      (l10n.ptSampleRow, l10n.ptSampleRowSets),
                      (l10n.ptSamplePlank, l10n.ptSamplePlankSets),
                    ])
                      ListRow(icon: Icons.fitness_center, title: name, subtitle: sets),
                  ],
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpace.s8, start: AppSpace.s4),
                  child: Text(
                    l10n.ptSampleNote,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: FormaRoles.of(context).muted),
                  ),
                ),
                if (data.coaches.isNotEmpty || data.ownCoachOnly) ...[
                  SectionHeader(data.ownCoachOnly ? l10n.ptYourCoachTitle : l10n.ptCoachesTitle),
                  if (data.coaches.isEmpty) AppAlert(tone: Tone.neutral, message: l10n.ptNoCoachYet),
                  for (final c in data.coaches) ...[CoachProfileCard(coach: c), const SizedBox(height: AppSpace.s12)],
                ],
              ],
            ],
          ),
        ),
      )),
      bottomNavigationBar: data == null || !data.interest.canAsk
          ? null
          : SafeArea(
              minimum: const EdgeInsetsDirectional.all(AppSpace.gutter).resolve(Directionality.of(context)),
              child: FilledButton(
                onPressed: _busy ? null : _ask,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSpace.targetMin)),
                child: Text(l10n.ptAskButton),
              ),
            ),
    );
  }

  List<Widget> _status(PtInterest i) {
    final l10n = context.l10n;
    final (Tone, String)? status = switch (i.status) {
      _ when i.hasPt => (Tone.success, l10n.ptStatusActive),
      InterestStatus.pending => (Tone.info, l10n.ptStatusPending),
      InterestStatus.assigned => (Tone.success, i.coachName == null ? l10n.ptStatusAssignedNoName : l10n.ptStatusAssigned(i.coachName!)),
      InterestStatus.declined => (Tone.neutral, i.note.isEmpty ? l10n.ptStatusDeclined : l10n.ptStatusDeclinedNote(i.note)),
      InterestStatus.none => null,
    };
    return [if (status != null) AppAlert(tone: status.$1, message: status.$2)];
  }
}

/// A coach's photo, name, specialties, bio, certificates and results. Also used by Coaching → My coach.
class CoachProfileCard extends StatelessWidget {
  const CoachProfileCard({super.key, required this.coach});

  final CoachProfile coach;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final photo = Env.resolveAssetUrl(coach.photoUrl);
    final fallback = Container(
      width: AppSpace.s64,
      height: AppSpace.s64,
      color: r.surfaceSunken,
      child: Icon(Icons.person_outline, color: r.muted),
    );
    Widget lines(String title, List<String> items) => Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.labelMedium?.copyWith(color: r.muted)),
          for (final item in items) Text('• $item', style: text.bodyMedium),
        ],
      ),
    );
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: photo == null
                    ? fallback
                    : AppImage(
                        photo,
                        width: AppSpace.s64,
                        height: AppSpace.s64,
                        excludeFromSemantics: true,
                        fallback: fallback,
                      ),
              ),
              const SizedBox(width: AppSpace.s12),
              Expanded(child: Text(coach.name, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
            ],
          ),
          if (coach.specialties.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s12),
            Wrap(
              spacing: AppSpace.s8,
              runSpacing: AppSpace.s8,
              children: [for (final s in coach.specialties) StatusChip(label: s, tone: Tone.info)],
            ),
          ],
          if (coach.bio.isNotEmpty) ...[const SizedBox(height: AppSpace.s12), Text(coach.bio, style: text.bodyMedium)],
          if (coach.certificates.isNotEmpty) lines(l10n.ptCertificates, coach.certificates),
          if (coach.results.isNotEmpty) lines(l10n.ptResults, coach.results),
        ],
      ),
    );
  }
}
