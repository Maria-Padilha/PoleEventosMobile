import 'package:flutter/material.dart';

import '../../../core/services/api_service.dart';
import '../models/dashboard_data.dart';

class DashboardController extends ChangeNotifier {
  bool loading = false;
  String errorMessage = '';

  DashboardData? dashboard;

  String selectedMonth = 'todos';
  List<MonthOption> monthOptions = [
    MonthOption(label: 'Todos os meses', value: 'todos'),
  ];

  Future<void> carregarDashboard({String? mes}) async {
    if (loading) return;

    loading = true;
    errorMessage = '';
    notifyListeners();

    if (mes != null) {
      selectedMonth = mes;
    }

    try {
      final response = await ApiService.get(
        '/dashboard?mes=$selectedMonth',
        auth: true,
      );

      if (!response.success) {
        errorMessage = response.message;
        dashboard = null;
        return;
      }

      if (response.data is! Map<String, dynamic>) {
        errorMessage = 'Resposta inválida da API.';
        dashboard = null;
        return;
      }

      dashboard = DashboardData.fromJson(response.data);

      monthOptions = _buildMonthOptions(dashboard!.mesesComEventos);

      if (selectedMonth != 'todos') {
        final exists = monthOptions.any((item) => item.value == selectedMonth);

        if (!exists) {
          selectedMonth = 'todos';
          await carregarDashboard(mes: 'todos');
          return;
        }
      }
    } catch (error) {
      errorMessage = 'Erro ao carregar dashboard.';
      dashboard = null;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  List<MonthOption> _buildMonthOptions(List<String> months) {
    final options = months.map((month) {
      final parts = month.split('-');

      if (parts.length != 2) {
        return MonthOption(label: month, value: month);
      }

      final year = int.tryParse(parts[0]) ?? DateTime.now().year;
      final monthNumber = int.tryParse(parts[1]) ?? 1;

      final date = DateTime(year, monthNumber, 1);

      final label = _formatMonthLabel(date);

      return MonthOption(label: label, value: month);
    }).toList();

    options.sort((a, b) => b.value.compareTo(a.value));

    return [
      MonthOption(label: 'Todos os meses', value: 'todos'),
      ...options,
    ];
  }

  String _formatMonthLabel(DateTime date) {
    const months = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];

    return '${months[date.month - 1]} de ${date.year}';
  }
}

class MonthOption {
  MonthOption({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}