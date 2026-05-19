import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class ApiService {
  ApiService._();

  static const _storage = FlutterSecureStorage();

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final token = await _storage.read(key: 'token');

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (auth && token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<ApiResponse> get(
      String path, {
        bool auth = false,
      }) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$path');

      final response = await http.get(
        uri,
        headers: await _headers(auth: auth),
      );

      return _handleResponse(response);
    } catch (error) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        data: null,
        message: 'Não foi possível conectar com o servidor.',
      );
    }
  }

  static Future<ApiResponse> post(
      String path, {
        Map<String, dynamic>? body,
        bool auth = false,
      }) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$path');

      final response = await http.post(
        uri,
        headers: await _headers(auth: auth),
        body: jsonEncode(body ?? {}),
      );

      return _handleResponse(response);
    } catch (error) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        data: null,
        message: 'Não foi possível conectar com o servidor.',
      );
    }
  }

  static ApiResponse _handleResponse(http.Response response) {
    dynamic data;

    try {
      data = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    } catch (_) {
      data = null;
    }

    final success = response.statusCode >= 200 && response.statusCode < 300;

    String message = 'Erro na requisição';

    if (data is Map<String, dynamic>) {
      message = data['message']?.toString() ??
          data['error']?.toString() ??
          data['erro']?.toString() ??
          message;
    }

    return ApiResponse(
      success: success,
      statusCode: response.statusCode,
      data: data,
      message: success ? 'Sucesso' : message,
    );
  }

  static Future<ApiResponse> put(
      String path, {
        Map<String, dynamic>? body,
        bool auth = false,
      }) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$path');

      final response = await http.put(
        uri,
        headers: await _headers(auth: auth),
        body: jsonEncode(body ?? {}),
      );

      return _handleResponse(response);
    } catch (error) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        data: null,
        message: 'Não foi possível conectar com o servidor.',
      );
    }
  }

  static Future<ApiResponse> delete(
      String path, {
        bool auth = false,
      }) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$path');

      final response = await http.delete(
        uri,
        headers: await _headers(auth: auth),
      );

      return _handleResponse(response);
    } catch (error) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        data: null,
        message: 'Não foi possível conectar com o servidor.',
      );
    }
  }
}

class ApiResponse {
  ApiResponse({
    required this.success,
    required this.statusCode,
    required this.data,
    required this.message,
  });

  final bool success;
  final int statusCode;
  final dynamic data;
  final String message;
}