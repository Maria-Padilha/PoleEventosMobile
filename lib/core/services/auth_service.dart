import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class AuthService {
  AuthService._();

  static const _storage = FlutterSecureStorage();

  static Future<AuthResult> login({
    required String email,
    required String senha,
  }) async {
    final uri = Uri.parse('${AppConfig.baseUrl}/login');

    try {
      final response = await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'senha': senha,
        }),
      );

      final Map<String, dynamic> body = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : {};

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final token = body['token'] ??
            body['access_token'] ??
            body['data']?['token'] ??
            body['data']?['access_token'];

        final router = body['router'] ??
            body['data']?['router'] ??
            body['user']?['router'] ??
            'home';

        if (token != null) {
          await _storage.write(key: 'auth_token', value: token.toString());
        }

        await _storage.write(key: 'user_email', value: email);
        await _storage.write(key: 'router', value: router.toString());

        return AuthResult(
          success: true,
          message: body['message']?.toString() ?? 'Login realizado com sucesso.',
          router: router.toString(),
          token: token?.toString(),
        );
      }

      return AuthResult(
        success: false,
        message: body['message']?.toString() ??
            body['erro']?.toString() ??
            'E-mail ou senha inválidos.',
      );
    } catch (error) {
      return AuthResult(
        success: false,
        message: 'Não foi possível conectar com o servidor.',
      );
    }
  }

  static Future<String?> getToken() {
    return _storage.read(key: 'auth_token');
  }

  static Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
    await _storage.delete(key: 'user_email');
    await _storage.delete(key: 'router');
  }
}

class AuthResult {
  AuthResult({
    required this.success,
    required this.message,
    this.router,
    this.token,
  });

  final bool success;
  final String message;
  final String? router;
  final String? token;
}