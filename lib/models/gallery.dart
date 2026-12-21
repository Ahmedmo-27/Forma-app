/// Branch photos the gym shows in the app (GET /member-portal/gallery).
class GymGallery {
  const GymGallery({this.branches = const []});

  /// Branches the gym picked that have visible photos, in the gym's order.
  final List<GalleryBranch> branches;

  bool get isEmpty => branches.isEmpty;

  factory GymGallery.fromJson(Map<String, dynamic> j) => GymGallery(
    branches: (j['enabled'] == true ? j['branches'] as List? ?? const [] : const [])
        .whereType<Map<String, dynamic>>()
        .map(GalleryBranch.fromJson)
        .where((b) => b.photos.isNotEmpty)
        .toList(),
  );
}

class GalleryBranch {
  const GalleryBranch({required this.id, required this.name, required this.photos});

  final String id;
  final String name;

  /// Signed photo links.
  final List<String> photos;

  factory GalleryBranch.fromJson(Map<String, dynamic> j) => GalleryBranch(
    id: '${j['id'] ?? ''}',
    name: '${j['name'] ?? ''}',
    photos: (j['photos'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((p) => '${p['url'] ?? ''}')
        .where((u) => u.isNotEmpty)
        .toList(),
  );
}
