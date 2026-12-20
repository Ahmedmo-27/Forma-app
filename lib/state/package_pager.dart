import 'package:flutter/foundation.dart';

import '../models/catalog.dart';

/// Fetches one page of Shop packages.
typedef PackagePageLoader = Future<CatalogPackagePage> Function({String? category, String? search, required int page});

/// Paged Shop packages for one category and search: first page on [refresh],
/// the next on [loadMore], never two requests at once. A refresh started while
/// an older request is in flight wins; the older answer is dropped.
class PackagePager extends ChangeNotifier {
  PackagePager(this._load, {this.category});

  final PackagePageLoader _load;

  /// Category id (or [CatalogCategory.none]); null lists every package.
  final String? category;

  String _search = '';
  String get search => _search;

  final List<CatalogPackage> items = [];
  List<CatalogCategory>? categories;
  int total = 0;
  int _page = 0;
  bool hasMore = false;

  /// First page not loaded yet (or reloading after a failure), with nothing to show meanwhile.
  bool get initialLoading => _busy && _page == 0 && items.isEmpty;
  /// Asking for the first page again while the last answer stays on screen.
  bool get refreshing => _busy && _page == 0 && items.isNotEmpty;
  bool get loadingMore => _busy && _page > 0;

  /// The first page failed; nothing to show.
  bool failed = false;

  /// A later page failed; the list stays, with a retry at its end.
  bool moreFailed = false;

  bool _busy = false;
  int _generation = 0;
  bool _disposed = false;

  bool get loaded => _page > 0;

  Future<void> refresh({String? search}) async {
    if (search != null) _search = search.trim();
    final gen = ++_generation;
    _busy = true;
    failed = false;
    moreFailed = false;
    _page = 0; // The packages on screen stay until the answer arrives.
    hasMore = false;
    _notify();
    try {
      final result = await _load(category: category, search: _search, page: 1);
      if (gen != _generation) return;
      items
        ..clear()
        ..addAll(result.packages);
      categories = result.categories ?? categories;
      total = result.total;
      hasMore = result.hasMore;
      _page = 1;
    } catch (_) {
      if (gen != _generation) return;
      items.clear();
      failed = true;
    } finally {
      if (gen == _generation) {
        _busy = false;
        _notify();
      }
    }
  }

  Future<void> loadMore() async {
    if (_busy || !hasMore || _page == 0) return;
    final gen = _generation;
    _busy = true;
    moreFailed = false;
    _notify();
    try {
      final result = await _load(category: category, search: _search, page: _page + 1);
      if (gen != _generation) return;
      // Skip anything already shown, in case the list shifted between pages.
      final seen = items.map((p) => p.id).toSet();
      items.addAll(result.packages.where((p) => seen.add(p.id)));
      total = result.total;
      hasMore = result.hasMore && result.packages.isNotEmpty;
      _page = result.page;
    } catch (_) {
      if (gen != _generation) return;
      moreFailed = true;
    } finally {
      if (gen == _generation) {
        _busy = false;
        _notify();
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
