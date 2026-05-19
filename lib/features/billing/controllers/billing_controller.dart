import 'package:flutter/material.dart';

import '../../../core/services/api_service.dart';

class BillingController extends ChangeNotifier {
  bool loading = false;
  String mensagem = '';
  String errorMessage = '';
  String successMessage = '';

  Map<String, dynamic>? dashboard;

  List<dynamic> movimentacoes = [];
  List<dynamic> contas = [];
  List<dynamic> categorias = [];
  List<dynamic> periodos = [];
  List<dynamic> eventosFiltro = [];
  List<dynamic> produtosFiltro = [];

  int totalMovimentacoes = 0;
  int limit = 5;
  int page = 1;

  String search = '';
  String? tipo;
  String? status;
  int? contaId;
  String? periodoValue;
  int? eventoId;
  int? produtoId;
  int? saldoContaId;

  Future<void> carregarInicial() async {
    await Future.wait([
      buscarDashboard(),
      buscarMovimentacoesPaginado(),
      buscarContas(),
      buscarCategorias(),
      buscarPeriodos(),
      buscarEventosFiltro(),
      buscarProdutosFiltro(),
    ]);
  }

  Future<void> buscarDashboard() async {
    loading = true;
    mensagem = 'Carregando faturamento...';
    errorMessage = '';
    notifyListeners();

    try {
      final query = _buildDashboardQuery();

      final response = await ApiService.get(
        '/financeiro/dashboard$query',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        return;
      }

      if (response.data is Map<String, dynamic>) {
        dashboard = response.data['data'] is Map<String, dynamic>
            ? response.data['data'] as Map<String, dynamic>
            : response.data as Map<String, dynamic>;
      }
    } catch (error) {
      errorMessage = 'Erro ao carregar dashboard financeiro.';
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<void> buscarMovimentacoesPaginado() async {
    final offset = (page - 1) * limit;

    await buscarMovimentacoes(
      limitParam: limit,
      offsetParam: offset,
    );
  }

  Future<void> buscarMovimentacoes({
    int? limitParam,
    int? offsetParam,
  }) async {
    loading = true;
    mensagem = 'Carregando movimentações...';
    errorMessage = '';
    notifyListeners();

    try {
      final queryParams = <String, String>{};

      queryParams['limit'] = '${limitParam ?? limit}';
      queryParams['offset'] = '${offsetParam ?? 0}';

      if (search.trim().isNotEmpty) {
        queryParams['find'] = search.trim();
      }

      if (tipo != null && tipo!.isNotEmpty) {
        queryParams['tipo'] = tipo!;
      }

      if (status != null && status!.isNotEmpty) {
        queryParams['status'] = status!;
      }

      if (contaId != null) {
        queryParams['conta_id'] = '$contaId';
      }

      final periodo = periodoSelecionado;
      if (periodo != null) {
        if (periodo['data_inicio'] != null) {
          queryParams['data_inicio'] = periodo['data_inicio'].toString();
        }

        if (periodo['data_fim'] != null) {
          queryParams['data_fim'] = periodo['data_fim'].toString();
        }
      }

      if (eventoId != null) {
        queryParams['evento_id'] = '$eventoId';
      }

      if (produtoId != null) {
        queryParams['produto_id'] = '$produtoId';
      }

      final query = Uri(queryParameters: queryParams).query;

      final response = await ApiService.get(
        '/financeiro/movimentacoes?$query',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        movimentacoes = [];
        return;
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        movimentacoes = data['data'] is List ? data['data'] as List : [];

        final meta = data['meta'];
        if (meta is Map<String, dynamic>) {
          totalMovimentacoes = int.tryParse('${meta['total'] ?? 0}') ?? 0;
          limit = int.tryParse('${meta['limit'] ?? limit}') ?? limit;
        }
      }
    } catch (error) {
      errorMessage = 'Erro ao carregar movimentações financeiras.';
      movimentacoes = [];
    } finally {
      loading = false;
      mensagem = '';
      notifyListeners();
    }
  }

  Future<void> buscarContas() async {
    try {
      final response = await ApiService.get(
        '/financeiro/contas',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        notifyListeners();
        return;
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        contas = data['data'] is List ? data['data'] as List : [];

        // Caso sua API retorne algo tipo { data: { data: [] } }
        if (data['data'] is Map<String, dynamic>) {
          final innerData = data['data'] as Map<String, dynamic>;
          contas = innerData['data'] is List ? innerData['data'] as List : [];
        }
      }

      notifyListeners();
    } catch (error) {
      errorMessage = 'Erro ao carregar contas financeiras.';
      notifyListeners();
    }
  }

  Future<void> buscarCategorias() async {
    try {
      final response = await ApiService.get(
        '/financeiro/categorias',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        notifyListeners();
        return;
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        categorias = data['data'] is List ? data['data'] as List : [];

        // Caso sua API retorne algo tipo { data: { data: [] } }
        if (data['data'] is Map<String, dynamic>) {
          final innerData = data['data'] as Map<String, dynamic>;
          categorias =
          innerData['data'] is List ? innerData['data'] as List : [];
        }
      }

      notifyListeners();
    } catch (error) {
      errorMessage = 'Erro ao carregar categorias financeiras.';
      notifyListeners();
    }
  }

  Future<void> buscarPeriodos() async {
    try {
      final response = await ApiService.get(
        '/financeiro/periodos',
        auth: true,
      );

      if (response.data is Map<String, dynamic>) {
        periodos =
        response.data['data'] is List ? response.data['data'] as List : [];
      }
    } catch (_) {}
  }

  Future<void> buscarEventosFiltro() async {
    try {
      final response = await ApiService.get(
        '/financeiro/filtros/eventos',
        auth: true,
      );

      if (response.data is Map<String, dynamic>) {
        eventosFiltro =
        response.data['data'] is List ? response.data['data'] as List : [];
      }
    } catch (_) {}
  }

  Future<void> buscarProdutosFiltro() async {
    try {
      final response = await ApiService.get(
        '/financeiro/filtros/produtos',
        auth: true,
      );

      if (response.data is Map<String, dynamic>) {
        produtosFiltro =
        response.data['data'] is List ? response.data['data'] as List : [];
      }
    } catch (_) {}
  }

  Future<bool> criarMovimentacaoManual(Map<String, dynamic> payload) async {
    loading = true;
    mensagem = 'Registrando movimentação...';
    errorMessage = '';
    successMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.post(
        '/financeiro/movimentacoes',
        auth: true,
        body: payload,
      );

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      successMessage = 'Movimentação registrada!';

      await Future.wait([
        buscarDashboard(),
        buscarMovimentacoesPaginado(),
        buscarContas(),
      ]);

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
    buscarMovimentacoesPaginado();
  }

  Future<void> setTipo(String? value) async {
    tipo = value;
    page = 1;
    await atualizarFiltros();
  }

  Future<void> setStatus(String? value) async {
    status = value;
    page = 1;
    await atualizarFiltros();
  }

  Future<void> setConta(int? value) async {
    contaId = value;
    page = 1;
    await atualizarFiltros();
  }

  Future<void> setPeriodo(String? value) async {
    periodoValue = value;
    page = 1;
    await atualizarFiltros();
  }

  Future<void> setEvento(int? value) async {
    eventoId = value;
    page = 1;
    await atualizarFiltros();
  }

  Future<void> setProduto(int? value) async {
    produtoId = value;
    page = 1;
    await atualizarFiltros();
  }

  Future<void> setSaldoConta(int? value) async {
    saldoContaId = value;
    await buscarDashboard();
  }

  Future<void> atualizarFiltros() async {
    await Future.wait([
      buscarDashboard(),
      buscarMovimentacoesPaginado(),
    ]);
  }

  void nextPage() {
    if (page < pageCount) {
      page++;
      buscarMovimentacoesPaginado();
    }
  }

  void previousPage() {
    if (page > 1) {
      page--;
      buscarMovimentacoesPaginado();
    }
  }

  int get pageCount {
    if (limit == 0) return 1;
    final pages = (totalMovimentacoes / limit).ceil();
    return pages < 1 ? 1 : pages;
  }

  Map<String, dynamic>? get periodoSelecionado {
    if (periodoValue == null) return null;

    try {
      return periodos.firstWhere(
            (p) => p['value']?.toString() == periodoValue,
      ) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  String _buildDashboardQuery() {
    final queryParams = <String, String>{};

    final periodo = periodoSelecionado;

    if (periodo != null) {
      if (periodo['data_inicio'] != null) {
        queryParams['data_inicio'] = periodo['data_inicio'].toString();
      }

      if (periodo['data_fim'] != null) {
        queryParams['data_fim'] = periodo['data_fim'].toString();
      }
    }

    if (eventoId != null) {
      queryParams['evento_id'] = '$eventoId';
    }

    if (produtoId != null) {
      queryParams['produto_id'] = '$produtoId';
    }

    if (saldoContaId != null) {
      queryParams['saldo_conta_id'] = '$saldoContaId';
    }

    final query = Uri(queryParameters: queryParams).query;

    return query.isEmpty ? '' : '?$query';
  }

  double n(dynamic value) {
    if (value == null) return 0;

    if (value is num) return value.toDouble();

    return double.tryParse(value.toString().replaceAll(',', '.')) ?? 0;
  }

  Map<String, dynamic> get dashboardUI {
    final d = dashboard ?? {};
    final cards = d['cards'] is Map<String, dynamic>
        ? d['cards'] as Map<String, dynamic>
        : {};

    return {
      'receita_total': n(cards['receita_total']),
      'despesa_total': n(cards['despesa_total']),
      'saldo_total': n(cards['saldo_atual_total']),
      'lucro_total': n(cards['lucro_total']),
      'conta_mais_utilizada': d['conta_mais_utilizada'],
      'categorias_mais_utilizadas':
      d['categorias_mais_utilizadas'] is List
          ? d['categorias_mais_utilizadas']
          : [],
    };
  }
}