import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';

/// Error from the member portal API, carrying the backend's `code` when present.
class ApiException implements Exception {
  ApiException(this.statusCode, this.message, {this.code, this.sentToken});

  final int statusCode;
  final String message;
  final String? code;

  /// The session token the failed request carried, so a late answer for an old session can be told apart.
  final String? sentToken;

  /// The gym does not (or no longer) have the `mobile_app` entitlement.
  bool get isMobileAppDisabled => code == 'MOBILE_APP_NOT_ENABLED';

  /// The gym switched off the module this request belongs to; the session is fine.
  bool get isModuleDisabled => code == 'APP_MODULE_DISABLED';

  /// A guest asked for something only members have.
  bool get isMembersOnly => code == 'MEMBERS_ONLY';

  /// The gym stopped letting guests sign in.
  bool get isGuestAccessDisabled => code == 'GUEST_ACCESS_DISABLED';

  /// The session is gone: expired, revoked by a password change, or account disabled.
  bool get isAuthError => statusCode == 401;

  /// A 403 that ends the session: the gym turned the app or guest sign-in off,
  /// or the gym itself is locked. Other 403s (e.g. MEMBER_BLOCKED on a booking)
  /// are answers to one request and keep the member signed in.
  bool get endsSession =>
      statusCode == 403 &&
      (isMobileAppDisabled || isGuestAccessDisabled || code == null || code!.startsWith('TENANT_') || code!.startsWith('AUTH_'));

  @override
  String toString() => message;
}

/// Thin HTTP client for /api/member-portal.
///
/// Every request carries `X-Forma-Client: mobile`. The backend uses it to check
/// the gym's `mobile_app` entitlement and to return the session token in the
/// body (native apps have no cookie jar shared with the web portal).
class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
      : _http = httpClient ?? http.Client(),
        _baseUrl = (baseUrl ?? Env.apiBaseUrl).replaceAll(RegExp(r'/+$'), '');

  final http.Client _http;
  final String _baseUrl;
  String? token;

  static const _timeout = Duration(seconds: 15);
  static const _uploadTimeout = Duration(seconds: 60);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Forma-Client': 'mobile',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) => Uri.parse('$_baseUrl$path').replace(
        queryParameters: query?.map((k, v) => MapEntry(k, '$v')),
      );

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _http.get(_uri(path, query), headers: _headers));

  Future<Map<String, dynamic>> post(String path, [Map<String, dynamic>? body]) =>
      _send(() => _http.post(_uri(path), headers: _headers, body: jsonEncode(body ?? const {})));

  Future<Map<String, dynamic>> put(String path, [Map<String, dynamic>? body]) =>
      _send(() => _http.put(_uri(path), headers: _headers, body: jsonEncode(body ?? const {})));

  Future<Map<String, dynamic>> delete(String path) => _send(() => _http.delete(_uri(path), headers: _headers));

  /// Uploads one file as multipart form data under [field].
  Future<Map<String, dynamic>> postFile(String path, {required String field, required List<int> bytes, required String filename}) =>
      _send(() async {
        final request = http.MultipartRequest('POST', _uri(path))
          ..headers.addAll(Map.of(_headers)..remove('Content-Type'))
          ..files.add(http.MultipartFile.fromBytes(field, bytes, filename: filename));
        return http.Response.fromStream(await _http.send(request));
      }, timeout: _uploadTimeout);

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() request, {Duration timeout = _timeout}) async {
    final sentToken = token;
    http.Response res;
    try {
      res = await request().timeout(timeout);
    } on TimeoutException {
      throw ApiException(0, 'The server took too long to answer. Check your connection and try again.');
    } on http.ClientException {
      // Also covers a dropped connection: package:http wraps dart:io's
      // SocketException in a ClientException, and this file stays web-safe.
      throw ApiException(0, 'Could not reach the server. Check your connection and try again.');
    }

    Map<String, dynamic> data = const {};
    if (res.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) data = decoded;
      } on FormatException {
        // Non-JSON body (proxy error page); handled by the status check below.
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    final error = data['error'];
    final message = (data['message'] ??
            (error is Map ? error['message'] : null) ??
            'Something went wrong (${res.statusCode}). Try again.')
        .toString();
    throw ApiException(res.statusCode, message, code: data['code']?.toString(), sentToken: sentToken);
  }
}
