import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';

class InventoryItemDetailsSheet extends StatelessWidget {
  const InventoryItemDetailsSheet({
    super.key,
    required this.item,
  });

  final dynamic item;

  bool get isEquipamento => item?['tipo'] == 'equipamento';
  bool get isConsumivel => item?['tipo'] == 'consumivel';

  num n(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    return num.tryParse(value.toString().replaceAll(',', '.')) ?? 0;
  }

  String money(dynamic value) {
    final number = n(value);

    if (number <= 0) return '—';

    return NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    ).format(number);
  }

  String percent(dynamic value) {
    final number = n(value);
    return '${number.toStringAsFixed(0)}%';
  }

  String fmt(dynamic value) {
    return n(value).toString();
  }

  String get codigo {
    return item?['codigo']?.toString() ??
        item?['sku']?.toString() ??
        'ITEM-${item?['id'] ?? ''}';
  }

  String get nomeCriador {
    return item?['criador']?['nome']?.toString() ??
        item?['criador']?['name']?.toString() ??
        item?['criado_por']?['nome']?.toString() ??
        item?['criado_por']?['name']?.toString() ??
        'Sem criador';
  }

  num get saldoAtual {
    return n(
      item?['estoque']?['saldo_atual'] ??
          item?['saldo_atual'] ??
          item?['quantidade_atual'],
    );
  }

  num get totalOuSaldo {
    if (isConsumivel) return saldoAtual;

    return n(
      item?['estoque']?['quantidade_total'] ??
          item?['quantidade_total'],
    );
  }

  num get disponivel {
    if (isEquipamento) {
      return n(
        item?['estoque']?['quantidade_disponivel'] ??
            item?['quantidade_disponivel'],
      );
    }

    final reservada = n(
      item?['estoque']?['quantidade_reservada'] ??
          item?['quantidade_reservada'],
    );

    return (saldoAtual - reservada).clamp(0, double.infinity);
  }

  num get emUso {
    return n(
      item?['estoque']?['quantidade_em_uso'] ??
          item?['quantidade_em_uso'],
    );
  }

  num get reservada {
    return n(
      item?['estoque']?['quantidade_reservada'] ??
          item?['quantidade_reservada'],
    );
  }

  double get percDisponivel {
    final backend = item?['porcentagem_disponivel'];

    if (backend != null) return n(backend).toDouble();

    if (!isEquipamento || totalOuSaldo <= 0) return 0;

    return (disponivel / totalOuSaldo) * 100;
  }

  double get percUso {
    final backend = item?['porcentagem_uso'];

    if (backend != null) return n(backend).toDouble();

    if (!isEquipamento || totalOuSaldo <= 0) return 0;

    return (emUso / totalOuSaldo) * 100;
  }

  num get valorEmEstoque {
    final custo = n(item?['custo_medio'] ?? item?['custo_ultimo']);

    if (custo <= 0) return 0;

    if (isConsumivel) {
      return custo * saldoAtual;
    }

    if (isEquipamento) {
      return custo * disponivel;
    }

    return 0;
  }

  bool get estoqueBaixo {
    if (!isConsumivel) return false;

    if (item?['estoque_baixo'] is bool) {
      return item['estoque_baixo'] == true;
    }

    final minimo = n(item?['estoque_minimo']);

    return minimo > 0 && saldoAtual <= minimo;
  }

  List get eventosVinculados {
    return item?['eventos_vinculados'] is List
        ? item['eventos_vinculados'] as List
        : item?['eventos'] is List
        ? item['eventos'] as List
        : [];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.55,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBgColor : AppColors.bgColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 46,
                height: 5,
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.verde.withValues(alpha: 0.13),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.verde,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item?['nome']?.toString() ?? 'Detalhes do item',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    children: [
                      _Section(
                        title: 'Identificação',
                        children: [
                          _InfoRow(label: 'Código / SKU', value: codigo),
                          _InfoRow(
                            label: 'Tipo',
                            value: isEquipamento
                                ? 'Equipamento'
                                : isConsumivel
                                ? 'Consumível'
                                : item?['tipo']?.toString() ?? '—',
                          ),
                          _InfoRow(
                            label: 'Categoria',
                            value: item?['categoria']?.toString() ?? '—',
                          ),
                          _InfoRow(label: 'Criador', value: nomeCriador),
                        ],
                      ),

                      const SizedBox(height: 14),

                      _Section(
                        title: 'Estoque',
                        children: [
                          _InfoRow(label: 'Total / Saldo', value: fmt(totalOuSaldo)),
                          _InfoRow(label: 'Disponível', value: fmt(disponivel)),
                          _InfoRow(
                            label: 'Em uso',
                            value: isEquipamento ? fmt(emUso) : '—',
                          ),
                          _InfoRow(label: 'Reservada', value: fmt(reservada)),
                          _InfoRow(
                            label: '% Disponível',
                            value: isEquipamento ? percent(percDisponivel) : '—',
                          ),
                          _InfoRow(
                            label: '% Uso',
                            value: isEquipamento ? percent(percUso) : '—',
                          ),
                          _InfoRow(
                            label: 'Estoque mínimo',
                            value: isConsumivel
                                ? fmt(item?['estoque_minimo'])
                                : '—',
                          ),
                          _InfoRow(
                            label: 'Estoque baixo',
                            value: isConsumivel
                                ? estoqueBaixo
                                ? 'Sim'
                                : 'Não'
                                : '—',
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      _Section(
                        title: 'Custos',
                        children: [
                          _InfoRow(
                            label: 'Último custo',
                            value: money(item?['custo_ultimo']),
                          ),
                          _InfoRow(
                            label: 'Custo médio',
                            value: money(item?['custo_medio']),
                          ),
                          _InfoRow(
                            label: 'Valor em estoque',
                            value: money(valorEmEstoque),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      _Section(
                        title: 'Eventos vinculados',
                        children: eventosVinculados.isEmpty
                            ? [
                          const _InfoRow(
                            label: 'Eventos',
                            value: 'Nenhum evento vinculado',
                          ),
                        ]
                            : eventosVinculados.map((ev) {
                          final evento = ev?['evento'] ?? ev;

                          final nome = evento?['nome']?.toString() ??
                              'Evento #${evento?['id'] ?? ev?['evento_id'] ?? ''}';

                          final qtd = ev?['quantidade'] ?? 1;
                          final status = ev?['status']?.toString() ??
                              evento?['status']?.toString() ??
                              'reservado';

                          return _InfoRow(
                            label: nome,
                            value: 'Qtd: $qtd • $status',
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBgCard.withValues(alpha: 0.88)
            : AppColors.bgCard.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.verde.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.verde,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.58),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}