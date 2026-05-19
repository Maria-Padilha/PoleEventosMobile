import 'package:flutter/material.dart';

import '../../../core/services/api_service.dart';

class LocationsController extends ChangeNotifier {
  bool loading = false;
  String mensagem = '';
  String errorMessage = '';
  String successMessage = '';

  List<dynamic> enderecos = [];

  String search = '';
  String? uf;
  String? cidade;

  Future<void> buscarLocalizacoesEvento() async {
    loading = true;
    mensagem = 'Buscando localizações...';
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get(
        '/localizacao?tipo=evento',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        enderecos = [];
        return;
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        enderecos = data['data'] is List ? data['data'] as List : [];
      } else if (data is List) {
        enderecos = data;
      }
    } catch (error) {
      errorMessage = 'Erro ao buscar localizações.';
      enderecos = [];
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> cadastrarLocalizacao(Map<String, dynamic> payload) async {
    loading = true;
    mensagem = 'Cadastrando localização...';
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.post(
        '/localizacao',
        auth: true,
        body: {
          ...payload,
          'tipo': 'evento',
        },
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      successMessage = 'Localização cadastrada com sucesso!';
      await buscarLocalizacoesEvento();
      return true;
    } catch (error) {
      errorMessage = 'Erro ao cadastrar localização.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> atualizarLocalizacao(
      int id,
      Map<String, dynamic> payload,
      ) async {
    loading = true;
    mensagem = 'Atualizando localização...';
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.put(
        '/localizacao/$id',
        auth: true,
        body: {
          ...payload,
          'tipo': 'evento',
        },
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      successMessage = 'Localização atualizada com sucesso!';
      await buscarLocalizacoesEvento();
      return true;
    } catch (error) {
      errorMessage = 'Erro ao atualizar localização.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> deletarLocalizacao(int id) async {
    loading = true;
    mensagem = 'Excluindo localização...';
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.delete(
        '/localizacao/$id',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      successMessage = 'Localização excluída com sucesso!';
      await buscarLocalizacoesEvento();
      return true;
    } catch (error) {
      errorMessage = 'Erro ao excluir localização.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> buscarCep(String cep) async {
    final cepLimpo = cep.replaceAll(RegExp(r'\D'), '');

    if (cepLimpo.length != 8) return null;

    try {
      final response = await ApiService.get(
        '/cep/$cepLimpo',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        notifyListeners();
        return null;
      }

      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      }

      return null;
    } catch (error) {
      errorMessage = 'Erro ao buscar CEP.';
      notifyListeners();
      return null;
    }
  }

  void setSearch(String value) {
    search = value;
    notifyListeners();
  }

  void setUf(String? value) {
    uf = value;
    notifyListeners();
  }

  void setCidade(String? value) {
    cidade = value;
    notifyListeners();
  }

  List<dynamic> get enderecosFiltrados {
    return enderecos.where((e) {
      final termo = search.toLowerCase();

      final texto = [
        e?['nome'],
        e?['endereco'],
        e?['numero'],
        e?['bairro'],
        e?['cidade'],
        e?['uf'],
        e?['cep'],
        e?['complemento'],
        e?['referencia'],
        e?['descricao'],
      ].whereType<Object>().join(' ').toLowerCase();

      final matchSearch = termo.isEmpty || texto.contains(termo);

      final matchUf = uf == null ||
          e?['uf']?.toString().toUpperCase() == uf?.toUpperCase();

      final matchCidade = cidade == null ||
          e?['cidade']?.toString().toLowerCase() == cidade?.toLowerCase();

      return matchSearch && matchUf && matchCidade;
    }).toList();
  }

  List<String> get ufs {
    final set = <String>{};

    for (final e in enderecos) {
      final value = e?['uf']?.toString().trim().toUpperCase();
      if (value != null && value.isNotEmpty) set.add(value);
    }

    return set.toList()..sort();
  }

  List<String> get cidades {
    final set = <String>{};

    for (final e in enderecos) {
      final value = e?['cidade']?.toString().trim();
      if (value != null && value.isNotEmpty) set.add(value);
    }

    return set.toList()..sort();
  }
}