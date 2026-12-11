import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> posted;
  late SessionController session;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    posted = [];
    final client = MockClient((req) async {
      posted.add(req.url.path);
      return http.Response('{}', 200);
    });
    session = SessionController(api: ApiClient(httpClient: client, baseUrl: 'https://x.test/api'))
      ..status = SessionStatus.signedIn;
    session.api.token = 'new';
  });

  test('a late 401 for an older session keeps the current one', () async {
    await session.handleApiError(ApiException(401, 'expired', sentToken: 'old'));
    expect(session.status, SessionStatus.signedIn);
    expect(posted, isEmpty);
  });

  test('a 401 for this session signs out once, even when several calls fail together', () async {
    final e = ApiException(401, 'expired', sentToken: 'new');
    await Future.wait([session.handleApiError(e), session.handleApiError(e), session.handleApiError(e)]);
    expect(session.status, SessionStatus.signedOut);
    expect(session.signOutNotice, 'expired');
    expect(posted.where((p) => p.endsWith('/logout')), hasLength(1));
  });

  test('the error carries the token its request was sent with', () async {
    final api = ApiClient(httpClient: MockClient((_) async => http.Response('{"code":"X"}', 401)), baseUrl: 'https://x.test/api')
      ..token = 't1';
    await expectLater(api.get('/me'), throwsA(isA<ApiException>().having((e) => e.sentToken, 'sentToken', 't1')));
  });
}
