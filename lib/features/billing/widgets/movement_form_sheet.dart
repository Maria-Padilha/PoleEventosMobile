import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/billing_controller.dart';

class MovementFormSheet extends StatefulWidget {
  const MovementFormSheet({
    super.key,
  });

  @override
  State<MovementFormSheet> createState() => _MovementFormSheetState();
}

class _MovementFormSheetState extends State<MovementFormSheet> {
  final formKey = GlobalKey<FormState>();

  final descricaoController = TextEditingController();
  final valorController = TextEditingController();
  final observacoesController = TextEditingController();

  String tipo = 'entrada';
  String status = 'pago';

  int? contaId;
  int? categoriaId;
  int? eventoId;
  int? produtoId;

  DateTime dataMovimentacao = DateTime.now();

  @override
  void dispose() {
    descricaoController.dispose();
    valorController.dispose();
    observacoesController.dispose();
    super.dispose();
  }

  double _toDouble(String value) {
    return double.tryParse(
      value.replaceAll('.', '').replaceAll(',', '.'),
    ) ??
        0;
  }

  String _toApiDateTime(DateTime value) {
    final local = value.toLocal();

    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}:'
        '${local.second.toString().padLeft(2, '0')}';
  }

  String _formatDateTime(DateTime value) {
    final local = value.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} às '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  Future<void> escolherData() async {
    final date = await showDatePicker(
      context: context,
      initialDate: dataMovimentacao,
      firstDate: DateTime(DateTime.now().year - 3),
      lastDate: DateTime(DateTime.now().year + 3),
    );

    if (date == null) return;

    setState(() {
      dataMovimentacao = date;
    });
  }

  Future<void> salvar() async {
    final valid = formKey.currentState?.validate() ?? false;

    if (!valid) return;

    final controller = context.read<BillingController>();

    final payload = {
      'descricao': descricaoController.text.trim(),
      'tipo': tipo,
      'status': status,
      'valor': _toDouble(valorController.text),
      'data_movimentacao': _toApiDateTime(dataMovimentacao),
      'conta_id': contaId,
      'categoria_id': categoriaId,
      'evento_id': eventoId,
      'produto_id': produtoId,
      'observacoes': observacoesController.text.trim().isEmpty
          ? null
          : observacoesController.text.trim(),
    };

    final success = await controller.criarMovimentacaoManual(payload);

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
    final controller = context.watch<BillingController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.65,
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
                        Icons.add_card_outlined,
                        color: AppColors.verde,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Nova movimentação',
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
                        DropdownButtonFormField<String>(
                          value: tipo,
                          decoration: const InputDecoration(
                            labelText: 'Tipo *',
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
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => tipo = value);
                          },
                        ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<String>(
                          value: status,
                          decoration: const InputDecoration(
                            labelText: 'Status *',
                            prefixIcon: Icon(Icons.check_circle_outline),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'pago',
                              child: Text('Pago'),
                            ),
                            DropdownMenuItem(
                              value: 'pendente',
                              child: Text('Pendente'),
                            ),
                            DropdownMenuItem(
                              value: 'cancelado',
                              child: Text('Cancelado'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => status = value);
                          },
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: descricaoController,
                          decoration: const InputDecoration(
                            labelText: 'Descrição *',
                            prefixIcon: Icon(Icons.description_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe a descrição';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: valorController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Valor *',
                            prefixIcon: Icon(Icons.attach_money),
                          ),
                          validator: (value) {
                            final valor = _toDouble(value ?? '');

                            if (valor <= 0) {
                              return 'Informe um valor maior que zero';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Data da movimentação',
                            prefixIcon: Icon(Icons.schedule_outlined),
                          ),
                          child: Text(
                            _formatDateTime(dataMovimentacao),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<int>(
                          value: contaId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Conta *',
                            prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                            suffixIcon: controller.contas.isEmpty
                                ? IconButton(
                              onPressed: () {
                                controller.buscarContas();
                              },
                              icon: const Icon(Icons.refresh),
                            )
                                : null,
                          ),
                          items: controller.contas.map<DropdownMenuItem<int>>((conta) {
                            final id = int.tryParse('${conta['id']}');

                            final nome = conta['nome']?.toString() ??
                                conta['titulo']?.toString() ??
                                'Conta #$id';

                            final tipo = conta['tipo']?.toString();

                            return DropdownMenuItem<int>(
                              value: id,
                              child: Text(
                                tipo != null && tipo.isNotEmpty ? '$nome • $tipo' : nome,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).where((item) => item.value != null).toList(),
                          onChanged: (value) {
                            setState(() => contaId = value);
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Selecione uma conta';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<int>(
                          value: categoriaId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Categoria *',
                            prefixIcon: const Icon(Icons.sell_outlined),
                            suffixIcon: controller.categorias.isEmpty
                                ? IconButton(
                              onPressed: () {
                                controller.buscarCategorias();
                              },
                              icon: const Icon(Icons.refresh),
                            )
                                : null,
                          ),
                          items: controller.categorias.map<DropdownMenuItem<int>>((categoria) {
                            final id = int.tryParse('${categoria['id']}');

                            final nome = categoria['nome']?.toString() ??
                                categoria['titulo']?.toString() ??
                                'Categoria #$id';

                            final tipoCategoria = categoria['tipo']?.toString() ?? '';

                            return DropdownMenuItem<int>(
                              value: id,
                              child: Text(
                                tipoCategoria.isNotEmpty ? '$nome • $tipoCategoria' : nome,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).where((item) => item.value != null).toList(),
                          onChanged: (value) {
                            setState(() => categoriaId = value);
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Selecione uma categoria';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<int>(
                          value: eventoId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Evento vinculado',
                            prefixIcon: Icon(Icons.event_available_outlined),
                          ),
                          items: controller.eventosFiltro.map<DropdownMenuItem<int>>((evento) {
                            final id = int.tryParse('${evento['id']}');
                            final nome = evento['nome']?.toString() ?? 'Evento #$id';

                            return DropdownMenuItem<int>(
                              value: id,
                              child: Text(
                                nome,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).where((item) => item.value != null).toList(),
                          onChanged: (value) {
                            setState(() => eventoId = value);
                          },
                        ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<int>(
                          value: produtoId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Produto vinculado',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                          ),
                          items: controller.produtosFiltro.map<DropdownMenuItem<int>>((produto) {
                            final id = int.tryParse('${produto['id']}');
                            final nome = produto['nome']?.toString() ??
                                produto['descricao']?.toString() ??
                                'Produto #$id';

                            return DropdownMenuItem<int>(
                              value: id,
                              child: Text(
                                nome,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).where((item) => item.value != null).toList(),
                          onChanged: (value) {
                            setState(() => produtoId = value);
                          },
                        ),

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
                            onPressed:
                            controller.loading ? null : salvar,
                            icon: controller.loading
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Icon(Icons.save_outlined),
                            label: const Text('Salvar movimentação'),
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