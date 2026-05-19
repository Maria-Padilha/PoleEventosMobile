import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/services/api_service.dart';
import '../models/auth_user.dart';

class AuthController extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  bool loading = false;
  String? token;
  bool? master;
  String? tipoUsuario;
  AuthUser? user;
  dynamic google;
  String router = 'home';
  String mensagem = '';
  bool mensagemAuth = false;
  bool isAuthenticated = false;
  String errorMessage = '';
  String successMessage = '';
  bool recapAtivo = false;
  dynamic statusAssinatura;

  Future<void> init() async {
    token = await _storage.read(key: 'token');

    final userJson = await _storage.read(key: 'user');
    final masterStorage = await _storage.read(key: 'tpusr');

    if (userJson != null) {
      user = AuthUser.fromJson(jsonDecode(userJson));
    }

    if (masterStorage != null) {
      master = masterStorage == 'true' || masterStorage == '1';
    }

    isAuthenticated = token != null;

    notifyListeners();
  }

  Future<AuthResult> login({
    required String email,
    required String senha,
  }) async {
    loading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.post(
        '/login',
        body: {
          'email': email,
          'senha': senha,
        },
      );

      if (!response.success) {
        errorMessage = response.message;
        return AuthResult(success: false, error: errorMessage);
      }

      final data = response.data as Map<String, dynamic>;

      token = data['token']?.toString();

      if (token == null || token!.isEmpty) {
        errorMessage = 'Token não retornado pela API.';
        return AuthResult(success: false, error: errorMessage);
      }

      await _storage.write(key: 'token', value: token);

      final userData = data['user'];

      if (userData is Map<String, dynamic>) {
        user = AuthUser.fromJson(userData);
        await _storage.write(
          key: 'user',
          value: jsonEncode(user!.toJson()),
        );
      }

      google = data['google'];

      await perfil();

      await _storage.write(key: 'tpusr', value: master.toString());

      if (google is Map<String, dynamic>) {
        final googleMap = google as Map<String, dynamic>;
        final enabled = googleMap['enabled'] == true;
        final needsAuth = googleMap['needs_auth'] == true;

        if (enabled && needsAuth) {
          mensagem = 'Sua empresa precisa conectar o Google Agenda.';
          mensagemAuth = true;
          router = 'integracoes/google-calendar';

          isAuthenticated = true;
          successMessage = 'Login realizado com sucesso!';

          notifyListeners();

          await Future.delayed(const Duration(seconds: 5));

          mensagemAuth = false;
          notifyListeners();

          return AuthResult(
            success: true,
            user: user,
            token: token,
            router: router,
            message: successMessage,
          );
        }
      }

      isAuthenticated = true;
      router = 'home';
      successMessage = 'Login realizado com sucesso!';

      return AuthResult(
        success: true,
        user: user,
        token: token,
        router: router,
        message: successMessage,
      );
    } catch (error) {
      errorMessage = 'Erro ao realizar login';
      return AuthResult(success: false, error: errorMessage);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> perfil() async {
    loading = true;
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/perfil', auth: true);

      if (!response.success) {
        errorMessage = response.message;
        return;
      }

      final data = response.data as Map<String, dynamic>;

      final userData = data['user'];

      if (userData is Map<String, dynamic>) {
        user = AuthUser.fromJson(userData);

        await _storage.write(
          key: 'user',
          value: jsonEncode(user!.toJson()),
        );

        master = user!.master;
        tipoUsuario = user!.tipoUsuario;
      }

      google = data['google'];
      recapAtivo = data['recap_ativo'] == true;
    } catch (error) {
      errorMessage = 'Erro ao buscar perfil do usuário';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<AuthResult> logout() async {
    loading = true;
    errorMessage = '';
    notifyListeners();

    try {
      await ApiService.post('/logout', auth: true);

      await _clearLocalAuth();

      successMessage = 'Logout realizado com sucesso!';

      return AuthResult(success: true, message: successMessage);
    } catch (error) {
      await _clearLocalAuth();

      errorMessage = 'Sessão encerrada localmente';

      return AuthResult(success: false, error: errorMessage);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<AuthResult> alterarSenha({
    required String senhaAtual,
    required String novaSenha,
    required String confirmandoNovaSenha,
  }) async {
    loading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.post(
        '/alterar-senha',
        auth: true,
        body: {
          'current_password': senhaAtual,
          'new_password': novaSenha,
          'new_password_confirmation': confirmandoNovaSenha,
        },
      );

      if (!response.success) {
        errorMessage = response.message;
        return AuthResult(success: false, error: errorMessage);
      }

      successMessage = 'Senha alterada com sucesso!';

      return AuthResult(success: true, message: successMessage);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> buscarStatusAssinatura() async {
    loading = true;
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get(
        '/assinatura/status',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        return;
      }

      statusAssinatura = response.data;
    } catch (error) {
      errorMessage = 'Erro ao verificar status da assinatura';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<AuthResult> validateToken(String token) async {
    loading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/validar-token/$token');

      if (!response.success) {
        errorMessage = response.message;
        return AuthResult(success: false, error: errorMessage);
      }

      successMessage = 'Token validado com sucesso!';

      return AuthResult(success: true, data: response.data);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<AuthResult> validateEmail({
    required String nome,
    required String email,
    String? nascimento,
    String? cpfCnpj,
    String? telefone,
  }) async {
    loading = true;
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.post(
        '/validar-email',
        body: {
          'nome': nome,
          'email': email,
          'nascimento': nascimento,
          'cpf_cnpj': cpfCnpj,
          'telefone': telefone,
        },
      );

      if (!response.success) {
        errorMessage = response.message;
        return AuthResult(success: false, error: errorMessage);
      }

      successMessage = 'Email validado com sucesso!';

      return AuthResult(success: true, data: response.data);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<AuthResult> searchCep(String cep) async {
    loading = true;
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/cep/$cep');

      if (!response.success) {
        errorMessage = response.message;
        return AuthResult(success: false, error: errorMessage);
      }

      return AuthResult(success: true, data: response.data);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> checkAuth() async {
    final storageToken = await _storage.read(key: 'token');
    final storageUser = await _storage.read(key: 'user');

    if (storageToken != null && storageUser != null) {
      token = storageToken;
      user = AuthUser.fromJson(jsonDecode(storageUser));
      isAuthenticated = true;
      notifyListeners();
      return true;
    }

    isAuthenticated = false;
    notifyListeners();
    return false;
  }

  void clearMessages() {
    errorMessage = '';
    successMessage = '';
    notifyListeners();
  }

  Future<void> _clearLocalAuth() async {
    token = null;
    user = null;
    master = null;
    tipoUsuario = null;
    google = null;
    isAuthenticated = false;
    recapAtivo = false;

    await _storage.delete(key: 'token');
    await _storage.delete(key: 'user');
    await _storage.delete(key: 'tpusr');
  }
}

class AuthResult {
  AuthResult({
    required this.success,
    this.user,
    this.token,
    this.router,
    this.message,
    this.error,
    this.data,
  });

  final bool success;
  final AuthUser? user;
  final String? token;
  final String? router;
  final String? message;
  final String? error;
  final dynamic data;
}