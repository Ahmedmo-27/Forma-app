import 'package:forma_member/models/catalog.dart';

/// Serves [all] the way the server pages /catalog/packages: cheapest first,
/// filtered by category (the package's category name stands in for its id;
/// "none" for no category) and a case-insensitive name search, with the
/// category list on page 1.
CatalogPackagePage pageLocally(
  List<CatalogPackage> all, {
  String? category,
  String? search,
  int page = 1,
  int limit = 10,
}) {
  final q = (search ?? '').trim().toLowerCase();
  final matching = [
    for (final p in all)
      if ((category == null || category.isEmpty || (p.category ?? CatalogCategory.none) == category) &&
          (q.isEmpty || p.name.toLowerCase().contains(q)))
        p,
  ]..sort((a, b) => (a.price ?? 0).compareTo(b.price ?? 0));
  final start = (page - 1) * limit;
  final slice = matching.skip(start).take(limit).toList();

  List<CatalogCategory>? categories;
  if (page == 1) {
    final groups = <String, List<CatalogPackage>>{};
    for (final p in all) {
      groups.putIfAbsent(p.category ?? CatalogCategory.none, () => []).add(p);
    }
    categories = [
      for (final MapEntry(:key, :value) in groups.entries)
        CatalogCategory(
          id: key,
          name: key == CatalogCategory.none ? null : key,
          count: value.length,
          minPrice: value
              .map((p) => p.price)
              .whereType<num>()
              .where((v) => v > 0)
              .fold<num?>(null, (a, b) => a == null || b < a ? b : a),
        ),
    ];
  }
  return CatalogPackagePage(
    packages: slice,
    page: page,
    total: matching.length,
    hasMore: start + slice.length < matching.length,
    categories: categories,
  );
}
