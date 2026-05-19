import 'package:flutter/material.dart';
import 'package:http/http.dart';

import '../../../core/services/api_service.dart';

class EventsController extends ChangeNotifier {
  bool loading = false;
  String mensagem = '';
  String errorMessage = '';

  List<dynamic> eventos = [];

  int total = 0;
  int limit = 5;
  int page = 1;

  String search = '';
  String? status;
  int? mes;
  int? ano;

  dynamic eventoSelecionado;

  Future<dynamic> buscarEvento(int id) async {
    loading = true;
    mensagem = 'Buscando evento...';
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/eventos/$id', auth: true);

      if (!response.success) {
        errorMessage = response.message;
        return null;
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        eventoSelecionado = data['data'] ?? data;
        return eventoSelecionado;
      }

      return null;
    } catch (error) {
      errorMessage = 'Erro ao buscar evento.';
      return null;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> cadastrarEvento(Map<String, dynamic> payload) async {
    loading = true;
    mensagem = 'Cadastrando evento...';
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.post(
        '/eventos',
        body: payload,
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      await buscarEventosPaginado();
      return true;
    } catch (error) {
      errorMessage = 'Erro ao cadastrar evento.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> atualizarEvento(int id, Map<String, dynamic> payload) async {
    loading = true;
    mensagem = 'Atualizando evento...';
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.put(
        '/eventos/$id',
        body: payload,
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      await buscarEventosPaginado();
      return true;
    } catch (error) {
      errorMessage = 'Erro ao atualizar evento.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> excluirEvento(int id) async {
    loading = true;
    mensagem = 'Excluindo evento...';
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.delete(
        '/eventos/$id',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      await buscarEventosPaginado();
      return true;
    } catch (error) {
      errorMessage = 'Erro ao excluir evento.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<List<dynamic>> carregarChecklist(int eventoId) async {
    loading = true;
    mensagem = 'Carregando checklist...';
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get(
        '/eventos/$eventoId/checklist',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        return [];
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        final itens = data['itens'] ?? data['data'] ?? [];
        return itens is List ? itens : [];
      }

      return data is List ? data : [];
    } catch (error) {
      errorMessage = 'Erro ao carregar checklist.';
      return [];
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<List<dynamic>> gerarChecklist(int eventoId) async {
    loading = true;
    mensagem = 'Gerando checklist...';
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.post(
        '/eventos/$eventoId/checklist/gerar',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        return [];
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        final itens = data['itens'] ?? data['data'] ?? [];
        return itens is List ? itens : [];
      }

      return data is List ? data : [];
    } catch (error) {
      errorMessage = 'Erro ao gerar checklist.';
      return [];
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<bool> salvarChecklist({
    required int eventoId,
    required List<dynamic> itens,
  }) async {
    loading = true;
    mensagem = 'Salvando checklist...';
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.put(
        '/eventos/$eventoId/checklist',
        auth: true,
        body: {
          'itens': itens.map((item) {
            return {
              'item_id': item['item_id'],
              'status': item['status'],
            };
          }).toList(),
        },
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      return true;
    } catch (error) {
      errorMessage = 'Erro ao salvar checklist.';
      return false;
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<void> buscarEventos({
    String find = '',
    int? limitParam,
    int? offsetParam,
    int? mesParam,
    int? anoParam,
  }) async {
    loading = true;
    mensagem = 'Buscando eventos...';
    errorMessage = '';
    notifyListeners();

    try {
      final queryParams = <String, String>{};

      if (limitParam != null) queryParams['limit'] = limitParam.toString();
      if (offsetParam != null) queryParams['offset'] = offsetParam.toString();
      if (mesParam != null) queryParams['mes'] = mesParam.toString();
      if (anoParam != null) queryParams['ano'] = anoParam.toString();

      final query = Uri(queryParameters: queryParams).query;

      var path = '/eventos';

      if (find.isNotEmpty && query.isNotEmpty) {
        path = '/eventos?$find&$query';
      } else if (find.isNotEmpty) {
        path = '/eventos?$find';
      } else if (query.isNotEmpty) {
        path = '/eventos?$query';
      }

      final response = await ApiService.get(path, auth: true);

      if (!response.success) {
        errorMessage = response.message;
        eventos = [];
        return;
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        eventos = data['data'] is List ? data['data'] as List : [];

        final meta = data['meta'];
        if (meta is Map<String, dynamic>) {
          total = int.tryParse('${meta['total'] ?? 0}') ?? 0;
          limit = int.tryParse('${meta['limit'] ?? limit}') ?? limit;
        }
      }
    } catch (error) {
      errorMessage = 'Erro ao buscar eventos.';
      eventos = [];
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<void> buscarEventosPaginado() async {
    final offset = (page - 1) * limit;

    await buscarEventos(
      limitParam: limit,
      offsetParam: offset,
      mesParam: mes,
      anoParam: ano,
    );
  }

  void setSearch(String value) {
    search = value;
    notifyListeners();
  }

  void setStatus(String? value) {
    status = value;
    notifyListeners();
  }

  void setMes(int? value) {
    mes = value;
    page = 1;
    buscarEventosPaginado();
  }

  void setAno(int? value) {
    ano = value;
    page = 1;
    buscarEventosPaginado();
  }

  void setLimit(int value) {
    limit = value;
    page = 1;
    buscarEventosPaginado();
  }

  void nextPage() {
    final totalPages = pageCount;

    if (page < totalPages) {
      page++;
      buscarEventosPaginado();
    }
  }

  void previousPage() {
    if (page > 1) {
      page--;
      buscarEventosPaginado();
    }
  }

  int get pageCount {
    if (limit == 0) return 1;
    final pages = (total / limit).ceil();
    return pages < 1 ? 1 : pages;
  }

  List<dynamic> get eventosFiltrados {
    return eventos.where((evento) {
      final nome = evento?['nome']?.toString().toLowerCase() ?? '';
      final cliente = evento?['cliente']?['nome']?.toString().toLowerCase() ?? '';
      final local = evento?['localizacao']?['nome']?.toString().toLowerCase() ?? '';

      final termo = search.toLowerCase();

      final matchSearch = termo.isEmpty ||
          nome.contains(termo) ||
          cliente.contains(termo) ||
          local.contains(termo);

      final eventoStatus = evento?['status']?.toString();
      final matchStatus = status == null || status == eventoStatus;

      return matchSearch && matchStatus;
    }).toList();
  }
}