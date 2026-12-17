import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'demo_backend.dart';

/// Backend-ээс ирсэн алдаа. `code` нь backend-ийн `error` (жишээ нь SLOT_TAKEN), `message` нь монгол тайлбар.
class ApiException implements Exception {
  ApiException(this.status, this.code, [this.message]);

  final int status;
  final String code;
  final String? message;

  bool get isUnauthorized => status == 401;

  @override
  String toString() => message ?? code;
}

/// Бүх API дуудлага энэ классаар дамжина. Token-ийг автоматаар толгойд нэмнэ.
class ApiClient {
  ApiClient({required this.tokenProvider, this.localeProvider, http.Client? client, String? baseUrl})
      : _http = client ?? http.Client(),
        _base = baseUrl ?? apiBaseUrl;

  final String? Function() tokenProvider;

  /// Апп-ын хэл (mn/en). Backend AI зөвлөгөөг энэ хэлээр бичнэ.
  final String Function()? localeProvider;
  final http.Client _http;
  final String _base;

  Map<String, String> get _headers {
    final token = tokenProvider();
    return {
      'content-type': 'application/json',
      'accept-language': localeProvider?.call() ?? 'mn',
      if (token != null) 'authorization': 'Bearer $token',
    };
  }

  Uri _uri(String path, [Map<String, String>? query]) => Uri.parse('$_base$path').replace(queryParameters: query);

  Future<dynamic> get(String path, {Map<String, String>? query}) async => demoMode
      ? DemoBackend.instance.handle('GET', path, query, null)
      : _handle(await _http.get(_uri(path, query), headers: _headers));

  Future<dynamic> post(String path, [Object? body]) async => demoMode
      ? DemoBackend.instance.handle('POST', path, null, body)
      : _handle(await _http.post(_uri(path), headers: _headers, body: body == null ? null : jsonEncode(body)));

  Future<dynamic> patch(String path, Object body) async => demoMode
      ? DemoBackend.instance.handle('PATCH', path, null, body)
      : _handle(await _http.patch(_uri(path), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> delete(String path) async =>
      demoMode ? DemoBackend.instance.handle('DELETE', path, null, null) : _handle(await _http.delete(_uri(path), headers: _headers));

  dynamic _handle(http.Response res) {
    final body = res.body.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final map = body is Map<String, dynamic> ? body : const <String, dynamic>{};
    throw ApiException(res.statusCode, map['error'] as String? ?? 'HTTP_${res.statusCode}', map['message'] as String?);
  }
}
