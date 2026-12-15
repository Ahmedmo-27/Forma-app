import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/models/catalog.dart';
import 'package:forma_member/models/member_profile.dart';

void main() {
  test('package and subscription parse the per-class split', () {
    final pkg = CatalogPackage.fromJson({
      'id': 'p1', 'name': 'Functional', 'duration': '1 month', 'sessionCredits': 10,
      'sessionSplit': [
        {'name': 'Upper body', 'credits': 2},
        {'name': 'Lower body', 'credits': 5},
      ],
    });
    expect(pkg.sessionSplit.map((s) => '${s.name} ${s.credits}'), ['Upper body 2', 'Lower body 5']);
    expect(pkg.sessionSplit.first.left, isNull);

    final sub = Subscription.fromJson({
      'id': 's1', 'packageName': 'Functional', 'status': 'active',
      'sessionSplit': [{'name': 'Upper body', 'credits': 2, 'used': 1, 'left': 1}],
    });
    expect(sub.sessionSplit.single.left, 1);
    expect(Subscription.fromJson({'id': 's2'}).sessionSplit, isEmpty);
  });
}
