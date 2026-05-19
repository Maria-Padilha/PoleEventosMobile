import 'package:flutter/material.dart';

import '../../../core/services/api_service.dart';

class StockController extends ChangeNotifier {
  bool loading = false;
  String mensagem = '';
  String errorMessage = '';
  String successMessage = '';

  List<dynamic> itens = [];

  int total = 0;
  int limit = 5;
  int page = 1;

  String search = '';
  String? tipo;
  String? status;

  Future<void> buscarItensPaginado() async {
    final offset = (page - 1) * limit;

    await buscarItens(
      limitParam: limit,
      offsetParam: offset,
    );
  }

  Future<void> buscarItens({
    int? limitParam,
    int? offsetParam,
  }) async {
    loading = true;
    mensagem = 'Carregando itens...';
    errorMessage = '';
    notifyListeners();

    try {
      final queryParams = <String, String>{
        'limit': '${limitParam ?? limit}',
        'offset': '${offsetParam ?? 0}',
      };

      if (search.trim().isNotEmpty) {
        queryParams['find'] = search.trim();
      }

      final query = Uri(queryParameters: queryParams).query;

      final response = await ApiService.get(
        '/itens-inventario?$query',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        itens = [];
        return;
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        itens = data['data'] is List ? data['data'] as List : [];

        final meta = data['meta'];
        if (meta is Map<String, dynamic>) {
          total = int.tryParse('${meta['total'] ?? 0}') ?? 0;
          limit = int.tryParse('${meta['limit'] ?? limit}') ?? limit;
        }
      }
    } catch (error) {
      errorMessage = 'Erro ao carregar itens de inventário.';
      itens = [];
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<dynamic> buscarItemPorId(int id) async {
    loading = true;
    mensagem = 'Buscando item...';
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get(
        '/itens-inventario/$id',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        return null;
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        return data['data'] ?? data;
      }

      return null;
    } catch (error) {
      errorMessage = 'Erro ao buscar item.';
      return null;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> cadastrarItem(Map<String, dynamic> payload) async {
    loading = true;
    mensagem = 'Cadastrando item...';
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.post(
        '/itens-inventario',
        auth: true,
        body: payload,
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      successMessage = 'Item cadastrado com sucesso!';
      await buscarItensPaginado();
      return true;
    } catch (error) {
      errorMessage = 'Erro ao cadastrar item.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> atualizarItem(int id, Map<String, dynamic> payload) async {
    loading = true;
    mensagem = 'Atualizando item...';
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.put(
        '/itens-inventario/$id',
        auth: true,
        body: payload,
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      successMessage = 'Item atualizado com sucesso!';
      await buscarItensPaginado();
      return true;
    } catch (error) {
      errorMessage = 'Erro ao atualizar item.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> deletarItem(int id) async {
    loading = true;
    mensagem = 'Excluindo item...';
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.delete(
        '/itens-inventario/$id',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      successMessage = 'Item excluído com sucesso!';
      await buscarItensPaginado();
      return true;
    } catch (error) {
      errorMessage = 'Erro ao excluir item.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> registrarMovimentacao(Map<String, dynamic> payload) async {
    loading = true;
    mensagem = 'Registrando movimentação...';
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.post(
        '/estoque/movimentacoes',
        auth: true,
        body: payload,
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      successMessage = 'Movimentação registrada com sucesso!';
      await buscarItensPaginado();
      return true;
    } catch (error) {
      errorMessage = 'Erro ao registrar movimentação.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  void setSearch(String value) {
    search = value;
    page = 1;
    buscarItensPaginado();
  }

  void setTipo(String? value) {
    tipo = value;
    page = 1;
    notifyListeners();
  }

  void setStatus(String? value) {
    status = value;
    page = 1;
    notifyListeners();
  }

  List<dynamic> get itensFiltrados {
    return itens.where((item) {
      final q = search.toLowerCase().trim();

      final nome = item?['nome']?.toString().toLowerCase() ?? '';
      final codigo = getCodigo(item).toLowerCase();
      final descricao = item?['descricao']?.toString().toLowerCase() ?? '';

      final matchSearch = q.isEmpty ||
          nome.contains(q) ||
          codigo.contains(q) ||
          descricao.contains(q);

      final matchTipo = tipo == null || item?['tipo']?.toString() == tipo;
      final matchStatus = status == null || getStatus(item) == status;

      return matchSearch && matchTipo && matchStatus;
    }).toList();
  }

  void nextPage() {
    if (page < pageCount) {
      page++;
      buscarItensPaginado();
    }
  }

  void previousPage() {
    if (page > 1) {
      page--;
      buscarItensPaginado();
    }
  }

  int get pageCount {
    if (limit == 0) return 1;
    final pages = (total / limit).ceil();
    return pages < 1 ? 1 : pages;
  }

  String getCodigo(dynamic item) {
    return item?['codigo']?.toString() ??
        item?['sku']?.toString() ??
        'ITEM-${item?['id'] ?? ''}';
  }

  String getStatus(dynamic item) {
    if (item?['estoque']?['status'] != null) {
      return item['estoque']['status'].toString();
    }

    if (item?['status'] != null) {
      return item['status'].toString();
    }

    return 'disponivel';
  }
}