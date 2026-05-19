import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'inventory_item_details_sheet.dart';

class InventoryItemCard extends StatelessWidget {
  const InventoryItemCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onMovement,
    required this.onDelete,
  });

  final dynamic item;
  final VoidCallback onEdit;
  final VoidCallback onMovement;
  final VoidCallback onDelete;

  bool get isEquipamento => item?['tipo'] == 'equipamento';
  bool get isConsumivel => item?['tipo'] == 'consumivel';

  String get codigo {
    return item?['codigo']?.toString() ??
        item?['sku']?.toString() ??
        'ITEM-${item?['id'] ?? ''}';
  }

  String get status {
    return item?['estoque']?['status']?.toString() ??
        item?['status']?.toString() ??
        'disponivel';
  }

  String statusLabel(String value) {
    const map = {
      'disponivel': 'Disponível',
      'em_uso': 'Em uso',
      'manutencao': 'Manutenção',
      'esgotado': 'Esgotado',
      'acabando': 'Estoque baixo',
      'perdido': 'Perdido',
      'em_estoque': 'Em estoque',
      'indisponivel': 'Indisponível',
    };

    return map[value] ?? value;
  }

  Color statusColor(String value) {
    if (value == 'esgotado' || value == 'perdido') return Colors.red;
    if (value == 'acabando' || value == 'manutencao' || value == 'em_uso') {
      return Colors.orange;
    }
    if (value == 'em_estoque' || value == 'disponivel') return Colors.green;

    return AppColors.verde;
  }

  num n(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    return num.tryParse(value.toString().replaceAll(',', '.')) ?? 0;
  }

  num get saldoAtual {
    return n(
      item?['estoque']?['saldo_atual'] ??
          item?['saldo_atual'] ??
          item?['quantidade_atual'],
    );
  }

  num get quantidadeTotal {
    return n(
      item?['estoque']?['quantidade_total'] ??
          item?['quantidade_total'] ??
          saldoAtual,
    );
  }

  num get quantidadeDisponivel {
    return n(
      item?['estoque']?['quantidade_disponivel'] ??
          item?['quantidade_disponivel'],
    );
  }

  num get quantidadeEmUso {
    return n(
      item?['estoque']?['quantidade_em_uso'] ??
          item?['quantidade_em_uso'],
    );
  }

  double get percentualDisponivel {
    final backend = item?['porcentagem_disponivel'];

    if (backend != null) {
      return n(backend).toDouble();
    }

    if (!isEquipamento || quantidadeTotal <= 0) return 0;

    return (quantidadeDisponivel / quantidadeTotal) * 100;
  }

  void abrirDetalhes(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return InventoryItemDetailsSheet(item: item);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBgCard.withValues(alpha: 0.92)
            : AppColors.bgCard.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: color.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.055),
            blurRadius: 26,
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
                radius: 25,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(
                  isEquipamento
                      ? Icons.precision_manufacturing_outlined
                      : Icons.inventory_2_outlined,
                  color: color,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item?['nome']?.toString() ?? 'Item',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'SKU: $codigo',
                      style: TextStyle(
                        color: textColor.withValues(alpha: 0.55),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(statusLabel(status)),
                backgroundColor: color.withValues(alpha: 0.10),
                side: BorderSide(
                  color: color.withValues(alpha: 0.18),
                ),
              ),
            ],
          ),

          if (item?['descricao'] != null &&
              item['descricao'].toString().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              item['descricao'].toString(),
              style: TextStyle(
                color: textColor.withValues(alpha: 0.70),
                height: 1.35,
              ),
            ),
          ],

          const SizedBox(height: 14),

          if (isEquipamento)
            Row(
              children: [
                _QuantityBox(
                  label: 'Total',
                  value: quantidadeTotal.toString(),
                  color: AppColors.verde,
                ),
                const SizedBox(width: 8),
                _QuantityBox(
                  label: 'Disponível',
                  value: quantidadeDisponivel.toString(),
                  color: Colors.green,
                ),
                const SizedBox(width: 8),
                _QuantityBox(
                  label: 'Em uso',
                  value: quantidadeEmUso.toString(),
                  color: Colors.orange,
                ),
              ],
            )
          else
            Row(
              children: [
                _QuantityBox(
                  label: 'Saldo atual',
                  value: saldoAtual.toString(),
                  color: AppColors.verde,
                ),
                const SizedBox(width: 8),
                _QuantityBox(
                  label: 'Mínimo',
                  value: '${item?['estoque_minimo'] ?? 0}',
                  color: Colors.orange,
                ),
              ],
            ),

          if (isEquipamento) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (percentualDisponivel / 100).clamp(0, 1),
                minHeight: 8,
                backgroundColor: AppColors.verde.withValues(alpha: 0.10),
                valueColor: const AlwaysStoppedAnimation(AppColors.verde),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${percentualDisponivel.toStringAsFixed(0)}% disponível',
              style: TextStyle(
                color: textColor.withValues(alpha: 0.60),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => abrirDetalhes(context),
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Detalhes'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                color: Colors.blue,
              ),
              IconButton(
                onPressed: isEquipamento || isConsumivel ? onMovement : null,
                icon: const Icon(Icons.swap_horizontal_circle_outlined),
                color: AppColors.verde,
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                color: Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuantityBox extends StatelessWidget {
  const _QuantityBox({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withValues(alpha: 0.16),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.60),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}