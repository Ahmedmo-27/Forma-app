import '../../l10n/l10n.dart';
import '../../models/training.dart';
import '../coaching/coaching_screen.dart';

/// "10 reps × 60 kg", "12 reps", "45 sec", "5 km · 30 min".
String setText(AppLocalizations l10n, TrackingType type, TrainingSet s) {
  switch (type) {
    case TrackingType.time:
      return l10n.trainingSeconds(s.durationSec ?? 0);
    case TrackingType.distanceTime:
      return [
        if ((s.distanceM ?? 0) > 0) l10n.trainingKm(fmtNum(s.distanceM! / 1000, places: 2)),
        if ((s.durationSec ?? 0) > 0) l10n.trainingMinutes(fmtNum(s.durationSec! / 60)),
      ].join(' · ');
    case TrackingType.reps:
    case TrackingType.repsWeight:
      final reps = l10n.trainingReps(s.reps ?? 0);
      return (s.weightKg ?? 0) > 0 ? '$reps × ${fmtNum(s.weightKg, places: 2)} ${l10n.coachingKg}' : reps;
  }
}

/// A tip in the member's words: (title, body).
(String, String) insightText(AppLocalizations l10n, TrainingInsight i) {
  final name = i.exercise.of(l10n.localeName);
  return switch (i.type) {
    InsightType.record => (l10n.trainingTipRecordTitle, l10n.trainingTipRecord(name, i.set == null ? '' : setText(l10n, i.trackingType, i.set!))),
    InsightType.stall => (l10n.trainingTipStallTitle(name), l10n.trainingTipStall(i.days)),
    InsightType.weightFlat => (l10n.trainingTipWeightTitle, l10n.trainingTipWeight(i.days)),
    InsightType.noPlan => (l10n.trainingTipNoPlanTitle(i.visits), l10n.trainingTipNoPlan),
    InsightType.streak => (l10n.trainingTipStreakTitle(i.weeks), l10n.trainingTipStreak),
  };
}
