import 'dart:convert';
import 'dart:io';

import 'package:fe_sekty/api/model/api_constants.dart';
import 'package:fe_sekty/data/services/user_session.dart';
import 'package:http/http.dart' as http;

/// خطأ من الباك برسالة جاهزة للعرض للمستخدم.
class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// المكان الوحيد اللي بيكلم الـ API: بيبني الـ URL، يحط التوكن، ويحوّل أخطاء الباك لرسالة مقروءة.
abstract final class ApiClient {
  static const String _fallbackMessage = 'Something went wrong. Please try again.';

  /// [path] زي "/rides" (بيتضاف بعد [ApiConstants.baseUrl]).
  static Uri uri(String path, [Map<String, String?>? query]) {
    final Uri base = Uri.parse('${ApiConstants.baseUrl}$path');
    final Map<String, String> params = {
      for (final entry in (query ?? const {}).entries)
        if (entry.value != null && entry.value!.isNotEmpty) entry.key: entry.value!,
    };
    return params.isEmpty ? base : base.replace(queryParameters: params);
  }

  static Map<String, String> _headers({bool json = false}) => {
    'Accept': 'application/json',
    'Accept-Language': 'en',
    if (json) 'Content-Type': 'application/json',
    if (UserSession.accessToken != null) 'Authorization': 'Bearer ${UserSession.accessToken}',
  };

  static Future<dynamic> get(String path, {Map<String, String?>? query}) =>
      _send(() => http.get(uri(path, query), headers: _headers()));

  static Future<dynamic> post(String path, {Object? body}) => _send(() => http.post(
    uri(path),
    headers: _headers(json: true),
    body: body == null ? null : jsonEncode(body),
  ));

  /// رفع ملف (multipart، اسم الخانة "file").
  static Future<dynamic> upload(String path, {required String fileName, required List<int> bytes}) =>
      _send(() async {
        final request = http.MultipartRequest('POST', uri(path))
          ..headers.addAll(_headers())
          ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));
        return http.Response.fromStream(await request.send());
      });

  /// طلب form-urlencoded (لـ /connect/token).
  static Future<dynamic> postForm(Uri url, Map<String, String> form) => _send(() => http.post(
    url,
    headers: {'Accept': 'application/json', 'Accept-Language': 'en'},
    body: form,
  ));

  static Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(ApiConstants.requestTimeout);
    } on SocketException {
      throw const ApiException('Cannot reach the server. Check your connection.');
    } on HttpException {
      throw const ApiException('Cannot reach the server. Check your connection.');
    } on Exception catch (e) {
      if (e.runtimeType.toString() == 'TimeoutException') {
        throw const ApiException('The server took too long to answer. Please try again.');
      }
      rethrow;
    }

    dynamic body;
    if (response.body.isNotEmpty) {
      try {
        body = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        body = null; // مش json
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return body;
    if (response.statusCode == 401) {
      throw const ApiException('Your session has ended. Please sign in again.', statusCode: 401);
    }
    throw ApiException(_messageOf(body) ?? _fallbackMessage, statusCode: response.statusCode);
  }

  // أشكال الأخطاء: ABP {error:{message,details}}، OpenIddict {error_description}، أو {message}.
  static String? _messageOf(dynamic body) {
    if (body is! Map) return null;
    final dynamic error = body['error'];
    if (error is Map) {
      final dynamic validation = error['validationErrors'];
      if (validation is List && validation.isNotEmpty && validation.first is Map) {
        return validation.first['message']?.toString() ?? error['message']?.toString();
      }
      return error['message']?.toString();
    }
    if (body['error_description'] != null) {
      final String text = body['error_description'].toString();
      return text.toLowerCase().contains('invalid username or password')
          ? 'Wrong e-mail or password.'
          : text;
    }
    return body['message']?.toString();
  }
}
