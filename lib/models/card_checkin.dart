/// A tap of the member's access card that can count for more than one thing
/// (a booked class, PT or open gym). From /member-portal/card-checkin/pending.
class CardCheckInOption {
  const CardCheckInOption({required this.key, required this.type, required this.title, this.startAt});

  /// `CLASS:slotId`, `PT`, `OPEN_GYM` or `OPEN_GYM:activity`: sent back as the choice.
  final String key;

  /// CLASS, PT or OPEN_GYM.
  final String type;
  final String title;
  final DateTime? startAt;

  factory CardCheckInOption.fromJson(Map<String, dynamic> json) => CardCheckInOption(
        key: json['key']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        startAt: DateTime.tryParse(json['startAt']?.toString() ?? '')?.toLocal(),
      );
}

class CardCheckInChoice {
  const CardCheckInChoice({
    required this.id,
    required this.locationName,
    required this.options,
    this.tappedAt,
    this.expiresAt,
  });

  final String id;
  final String locationName;
  final List<CardCheckInOption> options;
  final DateTime? tappedAt;
  final DateTime? expiresAt;

  bool get isOpen => expiresAt == null || expiresAt!.isAfter(DateTime.now());

  factory CardCheckInChoice.fromJson(Map<String, dynamic> json) => CardCheckInChoice(
        id: json['_id']?.toString() ?? '',
        locationName: json['locationName']?.toString() ?? '',
        options: (json['options'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CardCheckInOption.fromJson)
            .where((o) => o.key.isNotEmpty)
            .toList(),
        tappedAt: DateTime.tryParse(json['tappedAt']?.toString() ?? '')?.toLocal(),
        expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? '')?.toLocal(),
      );

  static List<CardCheckInChoice> listFromJson(Map<String, dynamic> data) => (data['entries'] as List? ?? const [])
      .whereType<Map<String, dynamic>>()
      .map(CardCheckInChoice.fromJson)
      .where((c) => c.id.isNotEmpty && c.options.isNotEmpty)
      .toList();
}
