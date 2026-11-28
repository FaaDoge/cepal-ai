// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;

String _resolveUrlForMobileDevice(String url) {
  final currentHost = html.window.location.hostname;
  if (currentHost != null &&
      currentHost.isNotEmpty &&
      currentHost != 'localhost' &&
      currentHost != '127.0.0.1') {
    return url
        .replaceFirst('127.0.0.1', currentHost)
        .replaceFirst('localhost', currentHost);
  }
  return url;
}

Future<Map<String, dynamic>?> postJsonPlatform(
  String url,
  Map<String, dynamic> body, {
  String? bearerToken,
  Duration timeout = const Duration(seconds: 10),
}) async {
  try {
    final targetUrl = _resolveUrlForMobileDevice(url);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (bearerToken != null && bearerToken.isNotEmpty)
        'Authorization': 'Bearer $bearerToken',
    };

    final req = await html.HttpRequest.request(
      targetUrl,
      method: 'POST',
      sendData: jsonEncode(body),
      requestHeaders: headers,
    ).timeout(timeout);

    final text = req.responseText;
    if (text == null || text.isEmpty) return null;
    final decoded = jsonDecode(text);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return null;
  } catch (_) {
    return null;
  }
}

Future<Map<String, dynamic>?> getJsonPlatform(
  String url, {
  String? bearerToken,
  Duration timeout = const Duration(seconds: 8),
}) async {
  try {
    final targetUrl = _resolveUrlForMobileDevice(url);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (bearerToken != null && bearerToken.isNotEmpty)
        'Authorization': 'Bearer $bearerToken',
    };

    final req = await html.HttpRequest.request(
      targetUrl,
      method: 'GET',
      requestHeaders: headers,
    ).timeout(timeout);

    final text = req.responseText;
    if (text == null || text.isEmpty) return null;
    final decoded = jsonDecode(text);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return null;
  } catch (_) {
    return null;
  }
}
