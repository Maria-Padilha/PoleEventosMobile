import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';

class MovementCard extends StatelessWidget {
  const MovementCard({
    super.key,
    required this.movimentacao,
    this.onTapEvento,
    this.onTapEstoque,
  });

  final dynamic movimentacao;
  final VoidCallback? onTapEvento;
  final VoidCallback? onTapEstoque;

  String money(dynamic value) {
    final n = double.tryParse('${value ?? 0}'.replaceAll(',', '.')) ?? 0;

    return NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    ).format(n);
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    DateTime? date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    date = date.toLocal();

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Color typeColor(String? tipo) {
    if (tipo == 'entrada') return Colors.green;
    if (tipo == 'saida') return Colors.red;
    return AppColors.verde;
  }

  String typeLabel(String? tipo) {
    if (tipo == 'entrada') return 'Entrada';
    if (tipo == 'saida') return 'Saída';
    return tipo ?? 'Movimentação';
  }

  Color statusColor(String? status) {
    if (status == 'pago') return Colors.green;
    if (status == 'pendente') return Colors.orange;
    if (status == 'cancelado') return Colors.red;
    return AppColors.verde;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    final tipo = movimentacao?['tipo']?.toString();
    final status = movimentacao?['status']?.toString();
    final color = typeColor(tipo);

    final categoria = movimentacao?['categoria']?['nome']?.toString() ??
        movimentacao?['categoria_nome']?.toString() ??
        'Sem categoria';

    final conta = movimentacao?['conta']?['nome']?.toString() ??
        movimentacao?['conta_nome']?.toString() ??
        'Sem conta';

    final descricao = movimentacao?['descricao']?.toString() ??
        movimentacao?['observacao']?.toString() ??
        'Movimentação financeira';

    final valor = movimentacao?['valor'];

    final hasEvento = movimentacao?['evento'] != null ||
        movimentacao?['evento_id'] != null;

    final hasEstoque = movimentacao?['movimentacao_estoque'] != null ||
        movimentacao?['movimentacaoEstoque'] != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBgCard.withValues(alpha: 0.92)
            : AppColors.bgCard.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.13),
                child: Icon(
                  tipo == 'entrada'
                      ? Icons.trending_up
                      : Icons.trending_down,
                  color: color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  descricao,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                money(valor),
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ChipInfo(
                label: typeLabel(tipo),
                color: color,
                icon: tipo == 'entrada'
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
              ),
              _ChipInfo(
                label: status ?? 'Sem status',
                color: statusColor(status),
                icon: Icons.circle,
              ),
            ],
          ),

          const SizedBox(height: 12),

          _InfoRow(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Conta',
            value: conta,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.sell_outlined,
            label: 'Categoria',
            value: categoria,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.calendar_month_outlined,
            label: 'Data',
            value: formatDate(
              movimentacao?['data_movimentacao'] ??
                  movimentacao?['created_at'],
            ),
          ),

          if (hasEvento || hasEstoque) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (hasEvento)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onTapEvento,
                      icon: const Icon(Icons.event_available_outlined),
                      label: const Text('Evento'),
                    ),
                  ),
                if (hasEvento && hasEstoque) const SizedBox(width: 8),
                if (hasEstoque)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onTapEstoque,
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: const Text('Estoque'),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ChipInfo extends StatelessWidget {
  const _ChipInfo({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 15, color: color),
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.10),
      side: BorderSide(
        color: color.withValues(alpha: 0.20),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Row(
      children: [
        Icon(icon, color: AppColors.verde, size: 18),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: textColor.withValues(alpha: 0.58),
            fontWeight: FontWeight.w700,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}