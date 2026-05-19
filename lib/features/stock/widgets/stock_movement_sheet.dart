import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../billing/controllers/billing_controller.dart';
import '../controllers/stock_controller.dart';

class StockMovementSheet extends StatefulWidget {
  const StockMovementSheet({
    super.key,
    required this.item,
  });

  final dynamic item;

  @override
  State<StockMovementSheet> createState() => _StockMovementSheetState();
}

class _StockMovementSheetState extends State<StockMovementSheet> {
  final formKey = GlobalKey<FormState>();

  final quantidadeController = TextEditingController(text: '1');
  final custoUnitarioController = TextEditingController();
  final observacoesController = TextEditingController();

  String tipoMovimentacao = 'entrada';
  String? origem = 'compra';

  int? contaId;
  int? categoriaId;

  bool vincularFinanceiro = true;

  bool get isEquipamento => widget.item?['tipo'] == 'equipamento';

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final billing = context.read<BillingController>();

      if (billing.contas.isEmpty) {
        await billing.buscarContas();
      }

      if (billing.categorias.isEmpty) {
        await billing.buscarCategorias();
      }
    });
  }

  @override
  void dispose() {
    quantidadeController.dispose();
    custoUnitarioController.dispose();
    observacoesController.dispose();
    super.dispose();
  }

  List<DropdownMenuItem<String>> get origensFiltradas {
    final origens = [
      {'title': 'Compra', 'value': 'compra', 'tipo': 'entrada'},
      {'title': 'Devolução de venda', 'value': 'devolucao_venda', 'tipo': 'entrada'},
      {'title': 'Volta da manutenção', 'value': 'volta_manutencao', 'tipo': 'entrada'},
      {'title': 'Item encontrado', 'value': 'encontrado', 'tipo': 'entrada'},

      {'title': 'Venda', 'value': 'venda', 'tipo': 'saida'},
      {'title': 'Devolução de compra', 'value': 'devolucao_compra', 'tipo': 'saida'},

      {'title': 'Perda', 'value': 'perda', 'tipo': 'ajuste'},
      {'title': 'Manutenção', 'value': 'manutencao', 'tipo': 'ajuste'},
    ];

    return origens
        .where((item) => item['tipo'] == tipoMovimentacao)
        .map(
          (item) => DropdownMenuItem<String>(
        value: item['value'],
        child: Text(item['title']!),
      ),
    )
        .toList();
  }

  bool get bloqueiaFinanceiro {
    return origem == 'perda' || origem == 'manutencao' || origem == 'encontrado';
  }

  double parseNumber(String value) {
    return double.tryParse(
      value.trim().replaceAll('.', '').replaceAll(',', '.'),
    ) ??
        0;
  }

  String nowLocalDateTime() {
    final d = DateTime.now();

    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')} '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}:'
        '${d.second.toString().padLeft(2, '0')}';
  }

  String formatNow() {
    final d = DateTime.now();

    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year} às '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  double get quantidadeAtual {
    if (isEquipamento) {
      return parseNumber('${widget.item?['quantidade_total'] ?? widget.item?['estoque']?['quantidade_total'] ?? 0}');
    }

    return parseNumber('${widget.item?['estoque']?['saldo_atual'] ?? widget.item?['saldo_atual'] ?? 0}');
  }

  String get impactoTexto {
    final qtd = parseNumber(quantidadeController.text);

    double futuro;

    if (tipoMovimentacao == 'entrada') {
      futuro = quantidadeAtual + qtd;
    } else if (tipoMovimentacao == 'saida') {
      futuro = quantidadeAtual - qtd;
      if (futuro < 0) futuro = 0;
    } else {
      futuro = quantidadeAtual + qtd;
    }

    return isEquipamento
        ? 'Total: ${quantidadeAtual.toStringAsFixed(0)} → ${futuro.toStringAsFixed(0)}'
        : 'Saldo: ${quantidadeAtual.toStringAsFixed(0)} → ${futuro.toStringAsFixed(0)}';
  }

  void onTipoMovimentacaoChanged(String? value) {
    if (value == null) return;

    setState(() {
      tipoMovimentacao = value;

      if (value == 'entrada') {
        origem = 'compra';
      } else if (value == 'saida') {
        origem = 'venda';
      } else {
        origem = 'perda';
      }
    });
  }

  Future<void> salvar() async {
    final valid = formKey.currentState?.validate() ?? false;

    if (!valid) return;

    final controller = context.read<StockController>();

    final payload = {
      'item_id': widget.item?['id'],
      'tipo_movimentacao': tipoMovimentacao,
      'origem': origem,
      'quantidade': quantidadeController.text.trim(),
      'custo_unitario': custoUnitarioController.text.trim().isEmpty
          ? null
          : custoUnitarioController.text.trim(),
      'observacoes': observacoesController.text.trim().isEmpty
          ? null
          : observacoesController.text.trim(),
      'evento_id': null,
      'data_movimentacao': nowLocalDateTime(),

      'vincular_financeiro': bloqueiaFinanceiro ? false : vincularFinanceiro,
      'conta_id': bloqueiaFinanceiro || !vincularFinanceiro ? null : contaId,
      'categoria_id': bloqueiaFinanceiro || !vincularFinanceiro ? null : categoriaId,
    };

    final success = await controller.registrarMovimentacao(payload);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? controller.successMessage : controller.errorMessage,
        ),
        backgroundColor: success ? AppColors.verde : Colors.red,
      ),
    );

    if (success) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockController>();
    final billing = context.watch<BillingController>();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.60,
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
                        Icons.swap_horizontal_circle_outlined,
                        color: AppColors.verde,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Movimentação de estoque',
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
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.verde.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.verde.withValues(alpha: 0.14),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.item?['nome']?.toString() ?? 'Item',
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'SKU: ${widget.item?['codigo'] ?? widget.item?['sku'] ?? '—'}',
                                style: TextStyle(
                                  color: textColor.withValues(alpha: 0.60),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                impactoTexto,
                                style: const TextStyle(
                                  color: AppColors.verde,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        DropdownButtonFormField<String>(
                          value: tipoMovimentacao,
                          decoration: const InputDecoration(
                            labelText: 'Tipo de movimentação *',
                            prefixIcon: Icon(Icons.swap_vert),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'entrada',
                              child: Text('Entrada'),
                            ),
                            DropdownMenuItem(
                              value: 'saida',
                              child: Text('Saída'),
                            ),
                            DropdownMenuItem(
                              value: 'ajuste',
                              child: Text('Ajuste'),
                            ),
                          ],
                          onChanged: onTipoMovimentacaoChanged,
                        ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<String>(
                          value: origem,
                          decoration: const InputDecoration(
                            labelText: 'Origem *',
                            prefixIcon: Icon(Icons.source_outlined),
                          ),
                          items: origensFiltradas,
                          onChanged: (value) {
                            setState(() => origem = value);
                          },
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Selecione a origem';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: quantidadeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Quantidade *',
                            prefixIcon: Icon(Icons.numbers_outlined),
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: (value) {
                            final qtd = parseNumber(value ?? '');

                            if (qtd <= 0) {
                              return 'Quantidade deve ser maior que zero';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: custoUnitarioController,
                          keyboardType: TextInputType.number,
                          enabled: origem != 'perda' &&
                              origem != 'manutencao' &&
                              origem != 'encontrado',
                          decoration: InputDecoration(
                            labelText: origem == 'volta_manutencao'
                                ? 'Preço manutenção'
                                : 'Custo unitário',
                            prefixIcon: const Icon(Icons.attach_money),
                          ),
                        ),

                        const SizedBox(height: 14),

                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Data da movimentação',
                            prefixIcon: Icon(Icons.schedule_outlined),
                            helperText: 'Preenchido automaticamente',
                          ),
                          child: Text(
                            formatNow(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        if (bloqueiaFinanceiro)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.orange.withValues(alpha: 0.20),
                              ),
                            ),
                            child: const Text(
                              'Essa origem não movimenta faturamento.',
                              style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        else ...[
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: vincularFinanceiro,
                            activeColor: AppColors.verde,
                            title: Text(
                              'Vincular com financeiro',
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() => vincularFinanceiro = value);
                            },
                          ),

                          if (vincularFinanceiro) ...[
                            const SizedBox(height: 12),

                            DropdownButtonFormField<int>(
                              value: contaId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Conta financeira',
                                prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                              ),
                              items: billing.contas
                                  .map<DropdownMenuItem<int>>((conta) {
                                final id = int.tryParse('${conta['id']}');
                                final nome = conta['nome']?.toString() ?? 'Conta #$id';
                                final tipo = conta['tipo']?.toString();

                                return DropdownMenuItem<int>(
                                  value: id,
                                  child: Text(
                                    tipo != null && tipo.isNotEmpty
                                        ? '$nome • $tipo'
                                        : nome,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              })
                                  .where((item) => item.value != null)
                                  .toList(),
                              onChanged: (value) {
                                setState(() => contaId = value);
                              },
                            ),

                            const SizedBox(height: 14),

                            DropdownButtonFormField<int>(
                              value: categoriaId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Categoria',
                                prefixIcon: Icon(Icons.sell_outlined),
                              ),
                              items: billing.categorias
                                  .map<DropdownMenuItem<int>>((categoria) {
                                final id = int.tryParse('${categoria['id']}');
                                final nome =
                                    categoria['nome']?.toString() ?? 'Categoria #$id';
                                final tipoCategoria =
                                categoria['tipo']?.toString();

                                return DropdownMenuItem<int>(
                                  value: id,
                                  child: Text(
                                    tipoCategoria != null && tipoCategoria.isNotEmpty
                                        ? '$nome • $tipoCategoria'
                                        : nome,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              })
                                  .where((item) => item.value != null)
                                  .toList(),
                              onChanged: (value) {
                                setState(() => categoriaId = value);
                              },
                            ),
                          ],
                        ],

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: observacoesController,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Observações',
                            prefixIcon: Icon(Icons.notes_outlined),
                          ),
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: stock.loading ? null : salvar,
                            icon: stock.loading
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Icon(Icons.check),
                            label: const Text('Registrar movimentação'),
                          ),
                        ),
                      ],
                    ),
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