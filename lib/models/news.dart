/// One saved notification (`GET /member-portal/news`).
class NewsItem {
  const NewsItem({
    required this.id,
    required this.kind,
    required this.section,
    required this.enTitle,
    required this.enBody,
    this.arTitle,
    this.arBody,
    required this.read,
    required this.createdAt,
  });

  final String id;
  final String kind;

  /// Where a tap lands, as in a push (`orders`, `bookings`, `coach`…); empty for text only.
  final String section;
  final String enTitle;
  final String enBody;
  final String? arTitle;
  final String? arBody;
  final bool read;
  final DateTime createdAt;

  /// Arabic when the app is in Arabic and the gym wrote it; English otherwise.
  String title(String lang) => lang == 'ar' && arTitle != null ? arTitle! : enTitle;
  String body(String lang) => lang == 'ar' && arTitle != null ? (arBody ?? '') : enBody;

  NewsItem asRead([bool read = true]) => NewsItem(
    id: id,
    kind: kind,
    section: section,
    enTitle: enTitle,
    enBody: enBody,
    arTitle: arTitle,
    arBody: arBody,
    read: read,
    createdAt: createdAt,
  );

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    final en = json['en'] is Map ? json['en'] as Map : const {};
    final ar = json['ar'] is Map ? json['ar'] as Map : null;
    return NewsItem(
      id: json['id']?.toString() ?? '',
      kind: json['kind']?.toString() ?? '',
      section: json['section']?.toString() ?? '',
      enTitle: en['title']?.toString() ?? '',
      enBody: en['body']?.toString() ?? '',
      arTitle: ar?['title']?.toString(),
      arBody: ar?['body']?.toString(),
      read: json['read'] == true,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '')?.toLocal() ?? DateTime(0),
    );
  }
}

class NewsPage {
  const NewsPage({required this.items, required this.unread, this.nextCursor});

  final List<NewsItem> items;
  final int unread;

  /// Pass as `before` for the next, older page; null on the last page.
  final String? nextCursor;

  factory NewsPage.fromJson(Map<String, dynamic> json) => NewsPage(
    items: (json['items'] as List? ?? const []).whereType<Map<String, dynamic>>().map(NewsItem.fromJson).toList(),
    unread: (json['unread'] as num?)?.toInt() ?? 0,
    nextCursor: json['nextCursor']?.toString(),
  );
}
