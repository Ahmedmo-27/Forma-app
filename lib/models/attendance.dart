/// GET /api/member-portal/attendance?page=&limit=
class AttendancePage {
  const AttendancePage({required this.items, required this.page, required this.limit, required this.total});

  final List<CheckIn> items;
  final int page;
  final int limit;
  final int total;

  bool get hasMore => page * limit < total;

  factory AttendancePage.fromJson(Map<String, dynamic> json) => AttendancePage(
        items: (json['items'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CheckIn.fromJson)
            .toList(),
        page: (json['page'] as num?)?.toInt() ?? 1,
        limit: (json['limit'] as num?)?.toInt() ?? 20,
        total: (json['total'] as num?)?.toInt() ?? 0,
      );
}

enum CheckInKind { gym, session, pt }

class CheckIn {
  const CheckIn({required this.id, required this.kind, this.at, this.sessionName, this.packageName, this.branch});

  final String id;
  final DateTime? at;
  final CheckInKind kind;
  final String? sessionName;
  final String? packageName;
  final String? branch;

  factory CheckIn.fromJson(Map<String, dynamic> json) => CheckIn(
        id: (json['id'] ?? '').toString(),
        at: json['at'] == null ? null : DateTime.tryParse(json['at'].toString())?.toLocal(),
        kind: switch (json['kind']) {
          'session' => CheckInKind.session,
          'pt' => CheckInKind.pt,
          _ => CheckInKind.gym,
        },
        sessionName: json['sessionName'] as String?,
        packageName: json['packageName'] as String?,
        branch: json['branch'] as String?,
      );
}
