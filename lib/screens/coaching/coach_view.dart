import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../../core/coaching_api.dart';
import '../../help/tour_controller.dart';
import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../models/training.dart';
import '../../theme/app_tokens.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import '../../widgets/coach_note_card.dart';
import '../training/pt_preview_screen.dart';
import 'form_clips_section.dart';
import 'pt_booking_section.dart';
import 'weekly_check_in_section.dart';
import 'monthly_report_screen.dart';

/// Coaching → My coach: who the coach is, form clips for them (PT only), and their latest notes on the member's
/// workouts. Notes only, no replies.
class CoachView extends StatefulWidget {
  const CoachView({super.key, required this.api, this.pickVideo, this.shrinker = const ClipShrinker(), this.tourPrefix = 'coachingTab'});

  final CoachingApi api;
  final VideoPicker? pickVideo;
  final ClipShrinker shrinker;

  /// Tour key prefix, from [CoachingHome].
  final String tourPrefix;

  @override
  State<CoachView> createState() => _CoachViewState();
}

class _CoachViewState extends State<CoachView> {
  CoachSection? _data;
  FormClipList? _clips;
  PtSessions? _pt;
  WeeklyCheckInList? _checkIn;
  bool _renewing = false;

  Future<void> _renew() async {
    setState(() => _renewing = true);
    try {
      await widget.api.renewPt();
      if (!mounted) return;
      showActionSnack(context, context.l10n.renewRequested);
      await _load();
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    } finally {
      if (mounted) setState(() => _renewing = false);
    }
  }
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      // Clips are extra: if they fail to load, the coach and notes still show.
      final clipsLoad = widget.api.formClips().then<FormClipList?>((c) => c, onError: (_) => null);
      final ptLoad = widget.api.ptSessions().then<PtSessions?>((p) => p, onError: (_) => null);
      final checkInLoad = widget.api.weeklyCheckIn().then<WeeklyCheckInList?>((c) => c, onError: (_) => null);
      final data = await widget.api.coachSection();
      final clips = await clipsLoad;
      final pt = await ptLoad;
      final checkIn = await checkInLoad;
      if (!mounted) return;
      setState(() {
        _data = data;
        _clips = clips;
        _pt = pt;
        _checkIn = checkIn;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = _data;
    Key tour(String id) => TourKeys.of('${widget.tourPrefix}_$id');
    final List<Widget> children;
    if (d == null && _error == null) {
      children = const [SkeletonList()];
    } else if (d == null) {
      children = [
        EmptyState(icon: Icons.cloud_off_outlined, message: actionErrorText(context, _error!), actionLabel: l10n.tryAgain, onAction: _load),
      ];
    } else {
      children = [
        if (d.coach != null) ...[CoachProfileCard(coach: d.coach!), const SizedBox(height: AppSpace.s8)],
        if (d.renewal case final renewal?) ...[
          PtRenewalCard(key: tour('renew'), renewal: renewal, onRenew: _renewing ? null : _renew),
          const SizedBox(height: AppSpace.s8),
        ],
        // Members without PT don't see booking unless they still have bookings to show.
        if (_pt case final pt? when pt.reason != 'PT_REQUIRED' || pt.bookings.isNotEmpty) ...[
          PtBookingSection(headerKey: tour('booking'), api: widget.api, data: pt, onChanged: _load),
          const SizedBox(height: AppSpace.s8),
        ],
        if (_checkIn case final c? when c.activePt) ...[
          // Keyed by week so a new week starts with a fresh form.
          WeeklyCheckInSection(
            key: ValueKey(c.weekKey),
            headerKey: tour('checkIn'),
            api: widget.api,
            data: c,
            onChanged: _load,
          ),
          const SizedBox(height: AppSpace.s8),
        ],
        if (_clips case final clips? when clips.activePt || clips.clips.isNotEmpty) ...[
          FormClipsSection(
            headerKey: tour('clips'),
            api: widget.api,
            data: clips,
            onChanged: _load,
            pickVideo: widget.pickVideo,
            shrinker: widget.shrinker,
          ),
          const SizedBox(height: AppSpace.s8),
        ],
        if (d.coach != null) ...[
          ListGroup(
            key: tour('report'),
            children: [
              ListRow(
                icon: Icons.insights_outlined,
                title: l10n.reportTitle,
                subtitle: l10n.reportSubtitle,
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => MonthlyReportScreen(api: widget.api))),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s8),
        ],
        SectionHeader(l10n.coachNotesTitle, key: tour('notes')),
        if (d.notes.isEmpty)
          AppAlert(tone: Tone.neutral, icon: Icons.sports_outlined, message: l10n.coachNotesEmpty)
        else
          for (final n in d.notes)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
              child: CoachNoteCard(
                note: n.note,
                heading: [
                  if (n.title.isNotEmpty) n.title,
                  AppDates.day(context, DateKey.parse(n.date)),
                ].join(' · '),
              ),
            ),
      ];
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: FadeIn(
        key: ValueKey(d != null),
        child: ListView(
          // Build it all so tours can spotlight sections further down.
          scrollCacheExtent: const ScrollCacheExtent.pixels(5000),
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s8, AppSpace.gutter, AppSpace.s32),
          children: children,
        ),
      ),
    );
  }
}
