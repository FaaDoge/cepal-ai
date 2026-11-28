import 'dart:convert';
import 'dart:io';

const String _lanFallbackHost = '10.207.4.166';
final HttpClient _sharedHttpClient = HttpClient()
  ..connectionTimeout = const Duration(seconds: 10)
  ..idleTimeout = const Duration(seconds: 60);

Future<Map<String, dynamic>?> _tryRequest(
  String method,
  String url, {
  Map<String, dynamic>? body,
  String? bearerToken,
  Duration timeout = const Duration(seconds: 8),
}) async {
  try {
    final uri = Uri.parse(url);
    final HttpClientRequest request = method == 'GET'
        ? await _sharedHttpClient.getUrl(uri).timeout(timeout)
        : await _sharedHttpClient.postUrl(uri).timeout(timeout);

    request.headers.set(
      HttpHeaders.contentTypeHeader,
      'application/json; charset=utf-8',
    );
    if (bearerToken != null && bearerToken.isNotEmpty) {
      request.headers.set(
        HttpHeaders.authorizationHeader,
        'Bearer $bearerToken',
      );
    }
    if (body != null && method != 'GET') {
      final encoded = utf8.encode(jsonEncode(body));
      request.contentLength = encoded.length;
      request.add(encoded);
    }

    final response = await request.close().timeout(timeout);
    final responseText = await response
        .transform(utf8.decoder)
        .join()
        .timeout(timeout);
    if (responseText.isEmpty) return null;

    final decoded = jsonDecode(responseText);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return null;
  } catch (_) {
    return null;
  }
}

Future<Map<String, dynamic>?> postJsonPlatform(
  String url,
  Map<String, dynamic> body, {
  String? bearerToken,
  Duration timeout = const Duration(seconds: 10),
}) async {
  final primaryResult = await _tryRequest(
    'POST',
    url,
    body: body,
    bearerToken: bearerToken,
    timeout: timeout,
  );
  if (primaryResult != null) return primaryResult;

  if (url.contains('127.0.0.1')) {
    final lanUrl = url.replaceFirst('127.0.0.1', _lanFallbackHost);
    return _tryRequest(
      'POST',
      lanUrl,
      body: body,
      bearerToken: bearerToken,
      timeout: timeout,
    );
  }
  return null;
}

Future<Map<String, dynamic>?> getJsonPlatform(
  String url, {
  String? bearerToken,
  Duration timeout = const Duration(seconds: 8),
}) async {
  final primaryResult = await _tryRequest(
    'GET',
    url,
    bearerToken: bearerToken,
    timeout: timeout,
  );
  if (primaryResult != null) return primaryResult;

  if (url.contains('127.0.0.1')) {
    final lanUrl = url.replaceFirst('127.0.0.1', _lanFallbackHost);
    return _tryRequest(
      'GET',
      lanUrl,
      bearerToken: bearerToken,
      timeout: timeout,
    );
  }
  return null;
}
