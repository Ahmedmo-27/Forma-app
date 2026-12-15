/// GET /api/member-portal/occupancy: how busy each branch is right now and
/// today's peak hours. Only branches the gym switched on are listed.
class GymOccupancy {
  const GymOccupancy({required this.branches, this.defaultLocationId});

  final List<BranchOccupancy> branches;
  final String? defaultLocationId;

  BranchOccupancy? branch(String? id) {
    if (branches.isEmpty) return null;
    return branches.firstWhere(
      (b) => b.locationId == (id ?? defaultLocationId),
      orElse: () => branches.firstWhere((b) => b.locationId == defaultLocationId, orElse: () => branches.first),
    );
  }

  factory GymOccupancy.fromJson(Map<String, dynamic> json) => GymOccupancy(
        branches: (json['branches'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(BranchOccupancy.fromJson)
            .toList(),
        defaultLocationId: json['defaultLocationId']?.toString(),
      );
}

enum BusyLevel { quiet, moderate, busy, packed }

/// A peak window in the gym's wall-clock time, "HH:mm".
class PeakWindow {
  const PeakWindow(this.start, this.end);
  final String start;
  final String end;

  static PeakWindow? fromJson(dynamic json) {
    if (json is! Map) return null;
    final s = json['start']?.toString();
    final e = json['end']?.toString();
    if (s == null || e == null) return null;
    return PeakWindow(s, e);
  }
}

class BranchOccupancy {
  const BranchOccupancy({
    required this.locationId,
    required this.name,
    this.level,
    this.count,
    this.percent,
    this.isPeakNow = false,
    this.currentPeak,
    this.nextPeak,
    this.today = const [],
  });

  final String locationId;
  final String name;

  /// null when the gym has not set its busy number.
  final BusyLevel? level;

  /// Members in the branch now; null unless the gym shows the headcount.
  final int? count;

  /// Percent of capacity (the gym's packed number = 100%); null when level is null.
  final int? percent;
  final bool isPeakNow;
  final PeakWindow? currentPeak;
  final PeakWindow? nextPeak;
  final List<PeakWindow> today;

  /// Nothing to show for this branch (no busy number and no peak hours today).
  bool get isEmpty => level == null && today.isEmpty && !isPeakNow;

  factory BranchOccupancy.fromJson(Map<String, dynamic> json) => BranchOccupancy(
        locationId: (json['locationId'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        level: switch (json['level']) {
          'quiet' => BusyLevel.quiet,
          'moderate' => BusyLevel.moderate,
          'busy' => BusyLevel.busy,
          'packed' => BusyLevel.packed,
          _ => null,
        },
        count: (json['count'] as num?)?.toInt(),
        percent: (json['percent'] as num?)?.toInt(),
        isPeakNow: json['isPeakNow'] == true,
        currentPeak: PeakWindow.fromJson(json['currentPeak']),
        nextPeak: PeakWindow.fromJson(json['nextPeak']),
        today: (json['today'] as List? ?? const []).map(PeakWindow.fromJson).whereType<PeakWindow>().toList(),
      );
}
