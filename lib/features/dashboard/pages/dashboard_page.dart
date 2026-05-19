import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/dashboard_controller.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final currencyFormatter = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
  );

  final numberFormatter = NumberFormat.decimalPattern('pt_BR');

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<DashboardController>().carregarDashboard();
    });
  }

  String formatCurrency(dynamic value) {
    return currencyFormatter.format(NumberHelper.toDouble(value));
  }

  String formatNumber(dynamic value) {
    return numberFormatter.format(NumberHelper.toDouble(value));
  }

  String formatPercent(dynamic value) {
    return '${NumberHelper.toDouble(value).toStringAsFixed(1).replaceAll('.', ',')}%';
  }

  String getVariationText(dynamic value) {
    final num = NumberHelper.toDouble(value);

    if (num > 0) {
      return '+${num.toStringAsFixed(1).replaceAll('.', ',')}% vs mês anterior';
    }

    if (num < 0) {
      return '${num.toStringAsFixed(1).replaceAll('.', ',')}% vs mês anterior';
    }

    return '0% vs mês anterior';
  }

  String getMoneyDiffText(dynamic value) {
    final num = NumberHelper.toDouble(value);

    if (num > 0) {
      return '↑ ${formatCurrency(num)} vs mês anterior';
    }

    if (num < 0) {
      return '↓ ${formatCurrency(num.abs())} vs mês anterior';
    }

    return 'Sem variação vs mês anterior';
  }

  List<KpiItem> buildKpis(Map<String, dynamic> cards) {
    return [
      KpiItem(
        label: 'Faturamento',
        value: formatCurrency(cards['faturamento_total']?['valor']),
        subtitle: getVariationText(
          cards['faturamento_total']?['variacao_percentual'],
        ),
        icon: Icons.payments_outlined,
        color: const Color(0xFF9C27B0),
      ),
      KpiItem(
        label: 'Total de Eventos',
        value: formatNumber(cards['total_eventos']?['valor']),
        subtitle:
        '+${formatNumber(cards['total_eventos']?['novos_no_mes'])} este mês',
        icon: Icons.event_available_outlined,
        color: const Color(0xFFE73470),
      ),
      KpiItem(
        label: 'Itens em Estoque',
        value: formatNumber(cards['itens_estoque']?['valor']),
        subtitle:
        '${formatNumber(cards['itens_estoque']?['baixo_estoque'])} com baixo nível',
        icon: Icons.inventory_2_outlined,
        color: const Color(0xFFFF9800),
      ),
      KpiItem(
        label: 'Pessoas Cadastradas',
        value: formatNumber(cards['pessoas_cadastradas']?['valor']),
        subtitle:
        '+${formatNumber(cards['pessoas_cadastradas']?['novos_no_mes'])} este mês',
        icon: Icons.groups_2_outlined,
        color: const Color(0xFFF44336),
      ),
      KpiItem(
        label: 'Taxa de Ocupação',
        value: formatPercent(cards['taxa_ocupacao']?['valor']),
        subtitle:
        'Mês anterior: ${formatPercent(cards['taxa_ocupacao']?['mes_anterior'])}',
        icon: Icons.percent_outlined,
        color: AppColors.verde,
      ),
      KpiItem(
        label: 'Ticket Médio',
        value: formatCurrency(cards['ticket_medio']?['valor']),
        subtitle: getMoneyDiffText(
          cards['ticket_medio']?['diferenca_mes_anterior'],
        ),
        icon: Icons.insert_chart_outlined,
        color: const Color(0xFF4CAF50),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final dashboard = controller.dashboard;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: _backgroundGradient(isDark),
      ),
      child: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => controller.carregarDashboard(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard Analítico',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Acompanhe os principais indicadores da empresa',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.70),
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 18),

                _MonthFilter(
                  controller: controller,
                ),

                const SizedBox(height: 18),

                if (controller.loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (controller.errorMessage.isNotEmpty)
                  _ErrorBox(
                    message: controller.errorMessage,
                    onRetry: () => controller.carregarDashboard(),
                  )
                else if (dashboard == null)
                    const _EmptyBlock(message: 'Nenhum dado encontrado.')
                  else ...[
                      _KpiGrid(
                        items: buildKpis(dashboard.cards),
                      ),

                      const SizedBox(height: 18),

                      _RevenueChartCard(
                        data: dashboard.graficos['receita_mensal'] is List
                            ? dashboard.graficos['receita_mensal'] as List
                            : [],
                      ),

                      const SizedBox(height: 18),

                      _StatusDonutCard(
                        data: dashboard.graficos['status_eventos'] is List
                            ? dashboard.graficos['status_eventos'] as List
                            : [],
                      ),

                      const SizedBox(height: 18),

                      _SimpleBarCard(
                        title: 'Top 5 Localizações',
                        data: dashboard.graficos['top_localizacoes'] is List
                            ? dashboard.graficos['top_localizacoes'] as List
                            : [],
                        labelKey: 'localizacao',
                      ),

                      const SizedBox(height: 18),

                      _SimpleBarCard(
                        title: 'Eventos por Tipo',
                        data: dashboard.graficos['eventos_por_tipo'] is List
                            ? dashboard.graficos['eventos_por_tipo'] as List
                            : [],
                        labelKey: 'tipo',
                      ),

                      const SizedBox(height: 18),

                      _InformativosCard(
                        informativos: dashboard.informativos,
                      ),

                      const SizedBox(height: 18),

                      _PessoasRelacionamentoCard(
                        data: dashboard.pessoasRelacionamentos,
                      ),

                      const SizedBox(height: 18),

                      _EstoqueCategoriaCard(
                        data: dashboard.estoquePorCategoria,
                      ),

                      const SizedBox(height: 18),

                      _ActivitiesCard(
                        data: dashboard.atividadesRecentes,
                      ),

                      const SizedBox(height: 18),

                      _AlertsCard(
                        data: dashboard.alertas,
                      ),
                    ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  LinearGradient _backgroundGradient(bool isDark) {
    if (isDark) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.darkBgColor,
          AppColors.darkBgColorSecondary,
          AppColors.verdeMedio,
        ],
      );
    }

    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFAF5EF),
        Color(0xFFF0E9DB),
        Color(0xFFE5DCCF),
        Color(0xFFDDD3C5),
      ],
    );
  }
}

class _MonthFilter extends StatelessWidget {
  const _MonthFilter({
    required this.controller,
  });

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: controller.selectedMonth,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Mês',
        prefixIcon: Icon(Icons.calendar_month_outlined),
      ),
      items: controller.monthOptions.map((item) {
        return DropdownMenuItem<String>(
          value: item.value,
          child: Text(item.label),
        );
      }).toList(),
      onChanged: controller.loading
          ? null
          : (value) {
        if (value == null) return;
        controller.carregarDashboard(mes: value);
      },
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({
    required this.items,
  });

  final List<KpiItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 650 ? 2 : 1;

        return GridView.builder(
          itemCount: items.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: crossAxisCount == 2 ? 2.15 : 2.8,
          ),
          itemBuilder: (context, index) {
            return _KpiCard(item: items[index]);
          },
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.item,
  });

  final KpiItem item;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return _BaseCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.label,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.65),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.58),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              item.icon,
              color: item.color,
              size: 27,
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenueChartCard extends StatelessWidget {
  const _RevenueChartCard({
    required this.data,
  });

  final List data;

  @override
  Widget build(BuildContext context) {
    final eventos = data
        .map((item) => NumberHelper.toDouble(item?['eventos']))
        .toList();

    final estoque = data
        .map((item) => NumberHelper.toDouble(item?['estoque']))
        .toList();

    final outros = data
        .map((item) => NumberHelper.toDouble(item?['outros']))
        .toList();

    final labels = data
        .map((item) => _formatCompactMonth(item?['mes']?.toString()))
        .toList();

    return _ChartCard(
      title: 'Receita Mensal',
      child: data.isEmpty
          ? const _EmptyChart()
          : SizedBox(
        height: 260,
        child: LineChart(
          LineChartData(
            minY: 0,
            titlesData: FlTitlesData(
              rightTitles: const AxisTitles(),
              topTitles: const AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();

                    if (index < 0 || index >= labels.length) {
                      return const SizedBox.shrink();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        labels[index],
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  },
                ),
              ),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              _lineChartBarData(eventos, AppColors.verde),
              _lineChartBarData(estoque, Colors.blue),
              _lineChartBarData(outros, Colors.orange),
            ],
          ),
        ),
      ),
    );
  }

  static LineChartBarData _lineChartBarData(List<double> values, Color color) {
    return LineChartBarData(
      spots: List.generate(
        values.length,
            (index) => FlSpot(index.toDouble(), values[index]),
      ),
      isCurved: true,
      color: color,
      barWidth: 3,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: color.withValues(alpha: 0.12),
      ),
    );
  }

  String _formatCompactMonth(String? ym) {
    if (ym == null || !ym.contains('-')) return '';

    final parts = ym.split('-');
    final month = int.tryParse(parts[1]) ?? 1;

    const labels = [
      'jan',
      'fev',
      'mar',
      'abr',
      'mai',
      'jun',
      'jul',
      'ago',
      'set',
      'out',
      'nov',
      'dez',
    ];

    return labels[month - 1];
  }
}

class _StatusDonutCard extends StatelessWidget {
  const _StatusDonutCard({
    required this.data,
  });

  final List data;

  @override
  Widget build(BuildContext context) {
    final values = data.map((item) {
      return NumberHelper.toDouble(item?['total']);
    }).toList();

    final total = values.fold<double>(0, (sum, item) => sum + item);

    return _ChartCard(
      title: 'Status dos Eventos',
      child: data.isEmpty
          ? const _EmptyChart()
          : Column(
        children: [
          SizedBox(
            height: 230,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 58,
                sectionsSpace: 2,
                sections: List.generate(data.length, (index) {
                  final value = values[index];
                  final percent = total == 0 ? 0 : (value / total) * 100;

                  return PieChartSectionData(
                    value: value,
                    color: ChartColors.colors[index % ChartColors.colors.length],
                    title: '${percent.toStringAsFixed(0)}%',
                    radius: 72,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(data.length, (index) {
              return _LegendChip(
                color: ChartColors.colors[index % ChartColors.colors.length],
                label: data[index]?['status']?.toString() ?? 'Sem status',
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _SimpleBarCard extends StatelessWidget {
  const _SimpleBarCard({
    required this.title,
    required this.data,
    required this.labelKey,
  });

  final String title;
  final List data;
  final String labelKey;

  @override
  Widget build(BuildContext context) {
    final maxValue = data.fold<double>(0, (max, item) {
      final value = NumberHelper.toDouble(item?['total']);
      return value > max ? value : max;
    });

    return _ChartCard(
      title: title,
      child: data.isEmpty
          ? const _EmptyChart()
          : Column(
        children: data.map((item) {
          final label = item?[labelKey]?.toString() ?? 'Não informado';
          final value = NumberHelper.toDouble(item?['total']);
          final percent = maxValue == 0 ? 0.0 : value / maxValue;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ProgressStatRow(
              label: label,
              value: value.toInt().toString(),
              percent: percent,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _InformativosCard extends StatelessWidget {
  const _InformativosCard({
    required this.informativos,
  });

  final Map<String, dynamic> informativos;

  @override
  Widget build(BuildContext context) {
    final items = [
      _SmallInfoItem(
        label: 'Eventos nos próximos 7 dias',
        value: informativos['eventos_proximos_7_dias'] ?? 0,
        color: Colors.green,
      ),
      _SmallInfoItem(
        label: 'Contratos gerados nos últimos 7 dias',
        value: informativos['contratos_ultimos_7_dias'] ?? 0,
        color: Colors.blue,
      ),
      _SmallInfoItem(
        label: 'Eventos realizados nos últimos 7 dias',
        value: informativos['eventos_realizados_ultimos_7_dias'] ?? 0,
        color: Colors.red,
      ),
      _SmallInfoItem(
        label: 'Eventos com pendência',
        value: informativos['eventos_com_pendencia'] ?? 0,
        color: Colors.orange,
      ),
    ];

    return _ChartCard(
      title: 'Informativos',
      child: Column(
        children: items.map((item) {
          return _SimpleInfoRow(
            label: item.label,
            value: item.value.toString(),
            color: item.color,
          );
        }).toList(),
      ),
    );
  }
}

class _PessoasRelacionamentoCard extends StatelessWidget {
  const _PessoasRelacionamentoCard({
    required this.data,
  });

  final List data;

  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      title: 'Pessoas & Relacionamento',
      child: data.isEmpty
          ? const _EmptyBlock(message: 'Nenhuma pessoa encontrada.')
          : Column(
        children: data.map((item) {
          final label = item?['tipo']?.toString() ?? 'Não informado';
          final percent = NumberHelper.toDouble(item?['percentual']);
          final total = NumberHelper.toDouble(item?['total']).toInt();

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ProgressStatRow(
              label: label,
              value: '${percent.toStringAsFixed(0)}% • $total pessoas',
              percent: percent / 100,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _EstoqueCategoriaCard extends StatelessWidget {
  const _EstoqueCategoriaCard({
    required this.data,
  });

  final List data;

  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      title: 'Estoque por Categoria',
      child: data.isEmpty
          ? const _EmptyBlock(message: 'Nenhuma categoria encontrada.')
          : Column(
        children: data.map((item) {
          return _SimpleInfoRow(
            label: item?['categoria']?.toString() ?? 'Não informado',
            value: item?['total']?.toString() ?? '0',
            color: AppColors.verde,
          );
        }).toList(),
      ),
    );
  }
}

class _ActivitiesCard extends StatelessWidget {
  const _ActivitiesCard({
    required this.data,
  });

  final List data;

  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      title: 'Atividades Recentes',
      child: data.isEmpty
          ? const _EmptyBlock(message: 'Nenhuma atividade recente encontrada.')
          : Column(
        children: data.take(5).map((item) {
          final visual = ActivityVisual.fromType(item?['tipo']?.toString());

          final title = item?['titulo']?.toString() ?? 'Atividade';
          final description = item?['descricao']?.toString();
          final text = description != null && description.isNotEmpty
              ? '$title - $description'
              : title;

          return _ActivityRow(
            icon: visual.icon,
            color: visual.color,
            text: text,
            time: item?['tempo_humano']?.toString() ?? '',
          );
        }).toList(),
      ),
    );
  }
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({
    required this.data,
  });

  final List data;

  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      title: 'Alertas Importantes',
      child: data.isEmpty
          ? const _EmptyBlock(message: 'Nenhum alerta importante no momento.')
          : Column(
        children: data.map((item) {
          final visual = AlertVisual.fromType(item?['tipo']?.toString());

          final title = item?['titulo']?.toString() ?? 'Alerta';
          final description = item?['descricao']?.toString();
          final text = description != null && description.isNotEmpty
              ? '$title: $description'
              : title;

          return _AlertRow(
            icon: visual.icon,
            color: visual.color,
            text: text,
            time: item?['tempo_humano']?.toString() ?? '',
          );
        }).toList(),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _BaseCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _BaseCard extends StatelessWidget {
  const _BaseCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBgCard.withValues(alpha: 0.92)
            : AppColors.bgCard.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.verde.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Erro ao carregar dashboard',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(message),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}

class _ProgressStatRow extends StatelessWidget {
  const _ProgressStatRow({
    required this.label,
    required this.value,
    required this.percent,
  });

  final String label;
  final String value;
  final double percent;

  @override
  Widget build(BuildContext context) {
    final safePercent = percent.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.verde,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: safePercent,
            minHeight: 6,
            backgroundColor: AppColors.verde.withValues(alpha: 0.10),
            valueColor: const AlwaysStoppedAnimation(AppColors.verde),
          ),
        ),
      ],
    );
  }
}

class _SimpleInfoRow extends StatelessWidget {
  const _SimpleInfoRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 5,
            backgroundColor: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.color,
    required this.text,
    required this.time,
  });

  final IconData icon;
  final Color color;
  final String text;
  final String time;

  @override
  Widget build(BuildContext context) {
    return _TimelineRow(
      icon: icon,
      color: color,
      text: text,
      time: time,
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({
    required this.icon,
    required this.color,
    required this.text,
    required this.time,
  });

  final IconData icon;
  final Color color;
  final String text;
  final String time;

  @override
  Widget build(BuildContext context) {
    return _TimelineRow(
      icon: icon,
      color: color,
      text: text,
      time: time,
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.icon,
    required this.color,
    required this.text,
    required this.time,
  });

  final IconData icon;
  final Color color;
  final String text;
  final String time;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: color,
            width: 3,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (time.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    time,
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.56),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    return const _EmptyBlock(message: 'Sem dados para exibir.');
  }
}

class _EmptyBlock extends StatelessWidget {
  const _EmptyBlock({
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.verde.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(backgroundColor: color),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}

class KpiItem {
  const KpiItem({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
}

class _SmallInfoItem {
  const _SmallInfoItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final dynamic value;
  final Color color;
}

class ActivityVisual {
  const ActivityVisual({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  factory ActivityVisual.fromType(String? type) {
    switch (type) {
      case 'evento':
        return const ActivityVisual(
          icon: Icons.event_available_outlined,
          color: Colors.green,
        );
      case 'cliente':
        return const ActivityVisual(
          icon: Icons.person_add_alt_outlined,
          color: Colors.blue,
        );
      case 'estoque':
        return const ActivityVisual(
          icon: Icons.inventory_2_outlined,
          color: Colors.orange,
        );
      case 'contrato':
        return const ActivityVisual(
          icon: Icons.description_outlined,
          color: Colors.purple,
        );
      case 'financeiro':
        return const ActivityVisual(
          icon: Icons.payments_outlined,
          color: Colors.red,
        );
      default:
        return const ActivityVisual(
          icon: Icons.history,
          color: Colors.grey,
        );
    }
  }
}

class AlertVisual {
  const AlertVisual({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  factory AlertVisual.fromType(String? type) {
    switch (type) {
      case 'estoque_baixo':
        return const AlertVisual(
          icon: Icons.warning_amber_rounded,
          color: Colors.orange,
        );
      case 'relatorio':
        return const AlertVisual(
          icon: Icons.info_outline,
          color: Colors.blue,
        );
      case 'sucesso':
        return const AlertVisual(
          icon: Icons.check_circle_outline,
          color: Colors.green,
        );
      default:
        return const AlertVisual(
          icon: Icons.info_outline,
          color: Colors.blue,
        );
    }
  }
}

class ChartColors {
  static const colors = [
    Color(0xFF4CAF50),
    Color(0xFF2196F3),
    Color(0xFFFFC107),
    Color(0xFF00BCD4),
    Color(0xFFD92525),
    Color(0xFF9C27B0),
  ];
}

class NumberHelper {
  static double toDouble(dynamic value) {
    if (value == null) return 0;

    if (value is num) return value.toDouble();

    return double.tryParse(value.toString()) ?? 0;
  }
}