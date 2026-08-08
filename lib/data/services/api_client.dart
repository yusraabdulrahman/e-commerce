import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Thrown for any failure talking to the API — network issues, bad
/// status codes, or unparsable bodies. Repositories catch this and
/// translate it into UI-friendly messages.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Thin wrapper around package:http that centralizes timeouts, error
/// mapping, and JSON decoding so repositories don't repeat this logic.
class ApiClient {
  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 15);

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<dynamic> get(String url) async {
    try {
      final response = await _client.get(Uri.parse(url)).timeout(_timeout);
      return _handleResponse(response);
    } on TimeoutException {
      throw ApiException('The request timed out. Check your connection.');
    } on http.ClientException {
      throw ApiException('Could not reach the server. Check your connection.');
    } on FormatException {
      throw ApiException('Received an unexpected response from the server.');
    }
  }

  Future<dynamic> post(String url, Map<String, dynamic> body) async {
    try {
      final response = await _client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      return _handleResponse(response);
    } on TimeoutException {
      throw ApiException('The request timed out. Check your connection.');
    } on http.ClientException {
      throw ApiException('Could not reach the server. Check your connection.');
    } on FormatException {
      throw ApiException('Received an unexpected response from the server.');
    }
  }

  dynamic _handleResponse(http.Response response) {
    final status = response.statusCode;

    if (status >= 200 && status < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    if (status == 401) {
      throw ApiException('Invalid username or password.', statusCode: status);
    }
    if (status == 404) {
      throw ApiException('The requested resource was not found.', statusCode: status);
    }
    if (status >= 500) {
      throw ApiException('The server is having issues. Please try again later.',
          statusCode: status);
    }
    throw ApiException('Something went wrong (code $status).', statusCode: status);
  }

  void dispose() => _client.close();
}
