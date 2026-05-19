import 'package:flutter/material.dart';

import '../../../core/services/api_service.dart';

class SettingsController extends ChangeNotifier {
  bool loading = false;
  String errorMessage = '';

  List<dynamic> pagamentos = [];

  String search = '';
  String? statusFilter;

  Future<void> buscarHistoricoPagamentos(int empresaId) async {
    loading = true;
    errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get(
        '/admin/empresas/$empresaId/historico-pagamentos?per_page=100',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        pagamentos = [];
        return;
      }

      final data = response.data;

      if (data is Map<String, dynamic>) {
        final historico = data['historico'] ??
            data['data']?['historico'] ??
            data['data'] ??
            [];

        pagamentos = historico is List
            ? historico.map(mapHistoricoPagamento).toList()
            : [];
      }
    } catch (error) {
      errorMessage = 'Erro ao buscar histórico de pagamentos.';
      pagamentos = [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> mapHistoricoPagamento(dynamic item) {
    return {
      'id': item?['id'],
      'numero': '${item?['id'] ?? ''}'.padLeft(6, '0'),
      'vencimento': item?['data_vencimento_nova'] ??
          item?['data_vencimento_anterior'],
      'valor': item?['valor_plano'],
      'situacao': formatarSituacao(item),
      'boletoUrl': item?['boleto_url'],
      'descricao': montarDescricao(item),
      'pagamento': formatarMetodoPagamento(item?['metodo_pagamento']),
      'observacao': item?['observacao'],
      'tipo': item?['tipo'],
      'status_assinatura': item?['status_assinatura'],
      'status_pagamento': item?['status_pagamento'],
      'data_pagamento': item?['data_pagamento'],
      'data_vencimento_anterior': item?['data_vencimento_anterior'],
      'data_vencimento_nova': item?['data_vencimento_nova'],
      'plano': item?['plano'],
      'responsavel': item?['responsavel'],
      'alterado_por': item?['alterado_por'],
      'created_at': item?['created_at'],
    };
  }

  String montarDescricao(dynamic item) {
    final plano = item?['plano']?['nome'] ?? 'Plano';
    final tipo = formatarTipo(item?['tipo']);

    return '$tipo • $plano';
  }

  String formatarTipo(dynamic tipo) {
    const tipos = {
      'pagamento_confirmado': 'Pagamento confirmado',
      'trial_liberado': 'Trial liberado',
      'pagamento_atrasado': 'Pagamento atrasado',
      'assinatura_suspensa': 'Assinatura suspensa',
      'assinatura_cancelada': 'Assinatura cancelada',
      'atualizacao_manual': 'Atualização manual',
      'alteracao_plano': 'Alteração de plano',
      'renovacao': 'Renovação',
    };

    return tipos[tipo?.toString()] ?? 'Atualização';
  }

  String formatarSituacao(dynamic item) {
    final statusAssinatura = item?['status_assinatura']?.toString();
    final statusPagamento = item?['status_pagamento']?.toString();

    if (statusAssinatura == 'ativa') return 'Pago';
    if (statusAssinatura == 'trial') return 'Trial';
    if (statusAssinatura == 'atrasada') return 'Vencido';
    if (statusAssinatura == 'suspensa') return 'Suspenso';
    if (statusAssinatura == 'cancelada') return 'Cancelado';

    if (statusPagamento == 'pago') return 'Pago';
    if (statusPagamento == 'pendente') return 'Em aberto';
    if (statusPagamento == 'vencido') return 'Vencido';
    if (statusPagamento == 'cancelado') return 'Cancelado';

    return 'Em aberto';
  }

  String formatarMetodoPagamento(dynamic metodo) {
    const metodos = {
      'cartao_credito': 'Cartão Crédito',
      'cartao': 'Cartão Crédito',
      'boleto': 'Boleto Bancário',
      'pix': 'Pix',
      'transferencia': 'Transferência Bancária',
    };

    return metodos[metodo?.toString()] ?? metodo?.toString() ?? 'Não informado';
  }

  void setSearch(String value) {
    search = value;
    notifyListeners();
  }

  void setStatus(String? value) {
    statusFilter = value;
    notifyListeners();
  }

  List<dynamic> get pagamentosFiltrados {
    return pagamentos.where((item) {
      final termo = search.toLowerCase().trim();

      final matchStatus =
          statusFilter == null || item['situacao'] == statusFilter;

      final texto = [
        item['numero'],
        item['descricao'],
        item['situacao'],
        item['valor'],
        item['pagamento'],
        item['observacao'],
      ].whereType<Object>().join(' ').toLowerCase();

      final matchSearch = termo.isEmpty || texto.contains(termo);

      return matchStatus && matchSearch;
    }).toList();
  }

  String get metodoPagamento {
    if (pagamentos.isEmpty) return 'Não informado';

    return pagamentos.first['pagamento']?.toString() ?? 'Não informado';
  }
}