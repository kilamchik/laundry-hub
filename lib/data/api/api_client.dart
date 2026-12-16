import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:laundry_hub/data/api/api_config.dart';
import 'package:laundry_hub/data/api/api_exception.dart';

/// Тонка обгортка над `http.Client`.
///
/// Усі мережеві збої та статуси, відмінні від 2xx, перетворюються
/// на [ApiException] — застосунок ніколи не «падає» через мережу.
class ApiClient {
  ApiClient({
    required String baseUrl,
    http.Client? client,
    Duration timeout = ApiConfig.timeout,
  }) : _root = baseUrl,
       _client = client ?? http.Client(),
       _requestTimeout = timeout;

  final String _root;
  final http.Client _client;
  final Duration _requestTimeout;

  /// GET-запит, що повертає розібраний JSON.
  Future<Object?> getJson(String path) async {
    final http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse('$_root$path'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(_requestTimeout);
    } on TimeoutException {
      throw const ApiException('Сервер не відповідає. Спробуйте пізніше');
    } on SocketException {
      throw const ApiException('Немає зʼєднання з сервером');
    } on http.ClientException {
      throw const ApiException('Не вдалося виконати запит');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromStatus(response.statusCode);
    }

    try {
      // bodyBytes + utf8, щоб коректно читалась кирилиця.
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException('Сервер повернув некоректні дані');
    }
  }
}
