/// Streak and milestone badges, computed on the phone from the member's check-ins.
///
/// Gyms have rest days, so the streak counts weeks in a row with at least one visit
/// (weeks start on Saturday, as in Egypt). This week still counts as open: the streak
/// only breaks once a whole week passes with no visit.
class VisitProgress {
  const VisitProgress({required this.weekStreak, required this.monthDays, required this.thisMonth, required this.total});

  /// Lifetime visit counts that earn a badge (same list as the server's training milestones).
  static const milestones = [10, 25, 50, 100, 150, 200, 300, 400, 500, 750, 1000];

  /// Weeks in a row that earn a streak badge: a month, a quarter, half a year, a year.
  static const streakMilestones = [4, 12, 26, 52];

  /// Visits a month that fill the monthly ring (about three a week).
  static const monthGoal = 12;

  final int weekStreak;
  final int thisMonth;

  /// Days of this month with a visit.
  final Set<int> monthDays;
  final int total;

  /// [visits] newest or oldest first, any order; [total] is the lifetime count from the server.
  // shortcut: the streak is read from the last 100 check-ins (the server's page cap), so it
  // tops out around 100 visits' worth of weeks; fetch more pages if anyone gets there.
  factory VisitProgress.from(Iterable<DateTime> visits, {required int total, required DateTime now}) {
    final weeks = visits.map(_weekStart).toSet();
    var week = _weekStart(now);
    if (!weeks.contains(week)) week = DateTime(week.year, week.month, week.day - 7); // this week isn't over yet
    var streak = 0;
    while (weeks.contains(week)) {
      streak++;
      week = DateTime(week.year, week.month, week.day - 7);
    }
    final thisMonth = visits.where((v) => v.year == now.year && v.month == now.month);
    return VisitProgress(
      weekStreak: streak,
      thisMonth: thisMonth.length,
      monthDays: {for (final v in thisMonth) v.day},
      total: total,
    );
  }

  /// When the streak breaks without another visit: the week after the latest one is over. Null with no visits.
  static DateTime? streakEnds(Iterable<DateTime> visits) {
    if (visits.isEmpty) return null;
    final week = _weekStart(visits.reduce((a, b) => a.isAfter(b) ? a : b));
    return DateTime(week.year, week.month, week.day + 14);
  }

  int get earned => milestones.where((m) => total >= m).length;

  double get monthRing => (thisMonth / monthGoal).clamp(0.0, 1.0);

  /// The next badge to earn; null once every badge is earned.
  int? get nextMilestone => earned < milestones.length ? milestones[earned] : null;

  /// 0..1 progress from the last earned badge to the next one.
  double get toNext {
    final next = nextMilestone;
    if (next == null) return 1;
    final prev = earned == 0 ? 0 : milestones[earned - 1];
    return (total - prev) / (next - prev);
  }

  /// Saturday 00:00 of the week [d] falls in (calendar days, so DST shifts don't matter).
  static DateTime _weekStart(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday % 7 + 1) % 7);
}
