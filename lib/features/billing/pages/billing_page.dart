import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/billing_controller.dart';
import '../widgets/movement_card.dart';
import '../widgets/movement_form_sheet.dart';

class BillingPage extends StatefulWidget {
  const BillingPage({super.key});

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  String money(dynamic value) {
    final n = double.tryParse('${value ?? 0}'.replaceAll(',', '.')) ?? 0;

    return NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    ).format(n);
  }

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<BillingController>().carregarInicial();
    });
  }

  Future<void> abrirMovimentacao() async {
    final controller = context.read<BillingController>();

    if (controller.contas.isEmpty) {
      await controller.buscarContas();
    }

    if (controller.categorias.isEmpty) {
      await controller.buscarCategorias();
    }

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return const MovementFormSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BillingController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    final dashboard = controller.dashboardUI;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.darkBgColor,
            AppColors.darkBgColorSecondary,
            AppColors.verdeMedio,
          ],
        )
            : const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFAF5EF),
            Color(0xFFF0E9DB),
            Color(0xFFE5DCCF),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: controller.carregarInicial,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Faturamento',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Dashboard financeiro e movimentações',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.70),
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 18),

                _DashboardCards(
                  receita: money(dashboard['receita_total']),
                  despesa: money(dashboard['despesa_total']),
                  lucro: money(dashboard['lucro_total']),
                  saldo: money(dashboard['saldo_total']),
                  lucroValor: controller.n(dashboard['lucro_total']),
                  saldoValor: controller.n(dashboard['saldo_total']),
                ),

                const SizedBox(height: 18),

                _TopInfoCards(
                  categoria: dashboard['categorias_mais_utilizadas'] is List &&
                      (dashboard['categorias_mais_utilizadas'] as List).isNotEmpty
                      ? (dashboard['categorias_mais_utilizadas'] as List).first
                      : null,
                  conta: dashboard['conta_mais_utilizada'],
                  money: money,
                ),

                const SizedBox(height: 18),

                _Filters(
                  controller: controller,
                ),

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: abrirMovimentacao,
                    icon: const Icon(Icons.add),
                    label: const Text('Nova movimentação'),
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  'Movimentações',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 12),

                if (controller.loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (controller.errorMessage.isNotEmpty)
                  _ErrorBox(
                    message: controller.errorMessage,
                    onRetry: controller.carregarInicial,
                  )
                else if (controller.movimentacoes.isEmpty)
                    const _EmptyMovements()
                  else ...[
                      ...controller.movimentacoes.map(
                            (mov) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: MovementCard(
                            movimentacao: mov,
                            onTapEvento: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Detalhe do evento vinculado será aberto depois.'),
                                ),
                              );
                            },
                            onTapEstoque: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Detalhe do estoque vinculado será aberto depois.'),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      _PaginationControls(controller: controller),
                    ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardCards extends StatelessWidget {
  const _DashboardCards({
    required this.receita,
    required this.despesa,
    required this.lucro,
    required this.saldo,
    required this.lucroValor,
    required this.saldoValor,
  });

  final String receita;
  final String despesa;
  final String lucro;
  final String saldo;
  final double lucroValor;
  final double saldoValor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _FinanceCard(
          title: 'Receita / Entradas',
          value: receita,
          icon: Icons.trending_up,
          color: Colors.green,
          subtitle: 'Todas as entradas movimentadas',
        ),
        const SizedBox(height: 12),
        _FinanceCard(
          title: 'Despesa / Saídas',
          value: despesa,
          icon: Icons.trending_down,
          color: Colors.red,
          subtitle: 'Todas as saídas movimentadas',
        ),
        const SizedBox(height: 12),
        _FinanceCard(
          title: 'Lucro total',
          value: lucro,
          icon: lucroValor >= 0 ? Icons.money_outlined : Icons.warning_amber,
          color: lucroValor >= 0 ? Colors.green : Colors.orange,
          subtitle: lucroValor >= 0 ? 'Positivo' : 'Atenção',
        ),
        const SizedBox(height: 12),
        _FinanceCard(
          title: 'Saldo de todas as contas',
          value: saldo,
          icon: Icons.account_balance_wallet_outlined,
          color: saldoValor > 0
              ? Colors.green
              : saldoValor == 0
              ? Colors.orange
              : Colors.red,
          subtitle: saldoValor > 0
              ? 'Saldo positivo'
              : saldoValor == 0
              ? 'Saldo zerado'
              : 'Saldo negativado',
        ),
      ],
    );
  }
}

class _TopInfoCards extends StatelessWidget {
  const _TopInfoCards({
    required this.categoria,
    required this.conta,
    required this.money,
  });

  final dynamic categoria;
  final dynamic conta;
  final String Function(dynamic value) money;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MiniInfoCard(
          title: 'Categoria mais utilizada',
          icon: Icons.sell_outlined,
          color: Colors.purple,
          content: categoria == null
              ? 'Sem dados'
              : '${categoria['nome'] ?? 'Categoria'} • ${categoria['tipo'] ?? ''}\n'
              '${categoria['qtd_movimentacoes'] ?? 0} mov. • ${money(categoria['valor_total'])}',
        ),
        const SizedBox(height: 12),
        _MiniInfoCard(
          title: 'Conta mais utilizada',
          icon: Icons.account_balance_outlined,
          color: Colors.blue,
          content: conta == null
              ? 'Sem dados'
              : '${conta['nome'] ?? 'Conta'} • ${conta['tipo'] ?? ''}\n'
              '${conta['qtd_movimentacoes'] ?? 0} mov. • ${money(conta['valor_total_movimentado'])}',
        ),
      ],
    );
  }
}

class _FinanceCard extends StatelessWidget {
  const _FinanceCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBgCard.withValues(alpha: 0.92)
            : AppColors.bgCard.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.055),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: color.withValues(alpha: 0.13),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.65),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniInfoCard extends StatelessWidget {
  const _MiniInfoCard({
    required this.title,
    required this.content,
    required this.icon,
    required this.color,
  });

  final String title;
  final String content;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBgCard.withValues(alpha: 0.88)
            : AppColors.bgCard.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.68),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.controller,
  });

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          onChanged: controller.setSearch,
          decoration: const InputDecoration(
            hintText: 'Pesquisar movimentações...',
            prefixIcon: Icon(Icons.search),
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: controller.tipo,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Todos')),
                  DropdownMenuItem(value: 'entrada', child: Text('Entrada')),
                  DropdownMenuItem(value: 'saida', child: Text('Saída')),
                ],
                onChanged: controller.setTipo,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: controller.status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Todos')),
                  DropdownMenuItem(value: 'pago', child: Text('Pago')),
                  DropdownMenuItem(value: 'pendente', child: Text('Pendente')),
                  DropdownMenuItem(value: 'cancelado', child: Text('Cancelado')),
                ],
                onChanged: controller.setStatus,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        DropdownButtonFormField<int>(
          value: controller.contaId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Conta',
            prefixIcon: Icon(Icons.account_balance_wallet_outlined),
          ),
          items: [
            const DropdownMenuItem<int>(
              value: null,
              child: Text('Todas as contas'),
            ),
            ...controller.contas.map<DropdownMenuItem<int>>((conta) {
              final id = int.tryParse('${conta['id']}');
              final nome = conta['nome']?.toString() ?? 'Conta';

              return DropdownMenuItem<int>(
                value: id,
                child: Text(nome),
              );
            }).where((item) => item.value != null),
          ],
          onChanged: controller.setConta,
        ),

        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: controller.periodoValue,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Período',
            prefixIcon: Icon(Icons.date_range_outlined),
          ),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('Todos os períodos'),
            ),
            ...controller.periodos.map<DropdownMenuItem<String>>((periodo) {
              final value = periodo['value']?.toString();
              final label = periodo['label']?.toString() ?? value ?? 'Período';

              return DropdownMenuItem<String>(
                value: value,
                child: Text(label),
              );
            }).where((item) => item.value != null),
          ],
          onChanged: controller.setPeriodo,
        ),
      ],
    );
  }
}

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({
    required this.controller,
  });

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OutlinedButton.icon(
          onPressed: controller.page > 1 ? controller.previousPage : null,
          icon: const Icon(Icons.chevron_left),
          label: const Text('Anterior'),
        ),
        Text(
          '${controller.page} / ${controller.pageCount}',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        OutlinedButton.icon(
          onPressed:
          controller.page < controller.pageCount ? controller.nextPage : null,
          icon: const Icon(Icons.chevron_right),
          label: const Text('Próxima'),
        ),
      ],
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          const Text(
            'Erro ao carregar faturamento',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(message),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}

class _EmptyMovements extends StatelessWidget {
  const _EmptyMovements();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 50),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 48),
            SizedBox(height: 12),
            Text(
              'Nenhuma movimentação encontrada.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}