import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/stock_controller.dart';

class InventoryItemFormSheet extends StatefulWidget {
  const InventoryItemFormSheet({
    super.key,
    this.item,
  });

  final dynamic item;

  @override
  State<InventoryItemFormSheet> createState() => _InventoryItemFormSheetState();
}

class _InventoryItemFormSheetState extends State<InventoryItemFormSheet> {
  final formKey = GlobalKey<FormState>();

  final nomeController = TextEditingController();
  final codigoController = TextEditingController();
  final categoriaController = TextEditingController();
  final descricaoController = TextEditingController();
  final observacoesController = TextEditingController();
  final quantidadeTotalController = TextEditingController();
  final estoqueMinimoController = TextEditingController();
  final custoMedioController = TextEditingController();
  final custoUltimoController = TextEditingController();

  String tipo = 'equipamento';
  String unidade = 'un';
  bool controlaEstoque = true;
  bool ativo = true;

  bool get isEdit => widget.item?['id'] != null;
  bool get isEquipamento => tipo == 'equipamento';
  bool get isConsumivel => tipo == 'consumivel';

  @override
  void initState() {
    super.initState();

    final item = widget.item;

    if (item != null) {
      nomeController.text = item['nome']?.toString() ?? '';
      codigoController.text = item['codigo']?.toString() ?? item['sku']?.toString() ?? '';
      categoriaController.text = item['categoria']?.toString() ?? '';
      descricaoController.text = item['descricao']?.toString() ?? '';
      observacoesController.text = item['observacoes']?.toString() ?? '';

      tipo = item['tipo']?.toString() ?? 'equipamento';
      unidade = item['unidade']?.toString() ?? 'un';

      quantidadeTotalController.text =
      '${item['quantidade_total'] ?? item['estoque']?['quantidade_total'] ?? 1}';

      estoqueMinimoController.text = '${item['estoque_minimo'] ?? ''}';
      custoMedioController.text = '${item['custo_medio'] ?? ''}';
      custoUltimoController.text = '${item['custo_ultimo'] ?? ''}';

      controlaEstoque = item['controla_estoque'] != false;
      ativo = item['ativo'] != false;
    }
  }

  @override
  void dispose() {
    nomeController.dispose();
    codigoController.dispose();
    categoriaController.dispose();
    descricaoController.dispose();
    observacoesController.dispose();
    quantidadeTotalController.dispose();
    estoqueMinimoController.dispose();
    custoMedioController.dispose();
    custoUltimoController.dispose();
    super.dispose();
  }

  double? parseDecimal(String value) {
    final raw = value.trim();

    if (raw.isEmpty) return null;

    final cleaned = raw
        .replaceAll('R\$', '')
        .replaceAll(' ', '')
        .replaceAll('.', '')
        .replaceAll(',', '.');

    return double.tryParse(cleaned);
  }

  int? parseIntValue(String value) {
    final raw = value.trim();

    if (raw.isEmpty) return null;

    return int.tryParse(raw);
  }

  Future<void> salvar() async {
    final valid = formKey.currentState?.validate() ?? false;

    if (!valid) return;

    final controller = context.read<StockController>();

    final payload = {
      'nome': nomeController.text.trim(),
      'codigo': codigoController.text.trim().toUpperCase(),
      'tipo': tipo,
      'categoria': categoriaController.text.trim().isEmpty
          ? null
          : categoriaController.text.trim(),
      'unidade': isConsumivel ? unidade : 'un',
      'controla_estoque': controlaEstoque,
      'descricao': descricaoController.text.trim().isEmpty
          ? null
          : descricaoController.text.trim(),
      'observacoes': observacoesController.text.trim().isEmpty
          ? null
          : observacoesController.text.trim(),
      'ativo': ativo,

      'custo_medio': parseDecimal(custoMedioController.text),
      'custo_ultimo': parseDecimal(custoUltimoController.text),

      'quantidade_total': isEquipamento
          ? (parseIntValue(quantidadeTotalController.text) ?? 1)
          : null,

      'estoque_minimo': isConsumivel
          ? parseDecimal(estoqueMinimoController.text)
          : null,
    };

    bool success;

    if (isEdit) {
      success = await controller.atualizarItem(
        int.parse('${widget.item['id']}'),
        payload,
      );
    } else {
      success = await controller.cadastrarItem(payload);
    }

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

  void onTipoChanged(String? value) {
    if (value == null) return;

    setState(() {
      tipo = value;
      controlaEstoque = true;

      if (tipo == 'equipamento') {
        unidade = 'un';
        estoqueMinimoController.clear();

        if (quantidadeTotalController.text.trim().isEmpty) {
          quantidadeTotalController.text = '1';
        }
      } else {
        quantidadeTotalController.clear();

        if (unidade.trim().isEmpty) {
          unidade = 'un';
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<StockController>();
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
                      child: Icon(
                        isEdit ? Icons.edit_outlined : Icons.add_box_outlined,
                        color: AppColors.verde,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEdit ? 'Editar item' : 'Novo item',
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
                        _SectionTitle(
                          icon: Icons.info_outline,
                          title: 'Informações básicas',
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: nomeController,
                          decoration: const InputDecoration(
                            labelText: 'Nome do item *',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe o nome do item';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: codigoController,
                          readOnly: isEdit,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: 'Código / SKU *',
                            prefixIcon: const Icon(Icons.qr_code_2_outlined),
                            helperText: isEdit
                                ? 'Código não pode ser alterado'
                                : 'Ex: CABINE-001',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe o código/SKU';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: categoriaController,
                          decoration: const InputDecoration(
                            labelText: 'Categoria',
                            prefixIcon: Icon(Icons.category_outlined),
                            hintText: 'Ex: Iluminação, Estrutura...',
                          ),
                        ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<String>(
                          value: tipo,
                          decoration: const InputDecoration(
                            labelText: 'Tipo *',
                            prefixIcon: Icon(Icons.tune_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'equipamento',
                              child: Text('Equipamento'),
                            ),
                            DropdownMenuItem(
                              value: 'consumivel',
                              child: Text('Consumível'),
                            ),
                          ],
                          onChanged: isEdit ? null : onTipoChanged,
                        ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<String>(
                          value: unidade,
                          decoration: const InputDecoration(
                            labelText: 'Unidade',
                            prefixIcon: Icon(Icons.straighten_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'un', child: Text('Unidade (un)')),
                            DropdownMenuItem(value: 'pct', child: Text('Pacote (pct)')),
                            DropdownMenuItem(value: 'cx', child: Text('Caixa (cx)')),
                            DropdownMenuItem(value: 'm', child: Text('Metro (m)')),
                            DropdownMenuItem(value: 'L', child: Text('Litro (L)')),
                            DropdownMenuItem(value: 'kg', child: Text('Quilo (kg)')),
                          ],
                          onChanged: isEquipamento
                              ? null
                              : (value) {
                            if (value == null) return;
                            setState(() => unidade = value);
                          },
                        ),

                        const SizedBox(height: 18),

                        _SectionTitle(
                          icon: Icons.inventory_outlined,
                          title: 'Controle de estoque',
                        ),
                        const SizedBox(height: 12),

                        if (isEquipamento)
                          TextFormField(
                            controller: quantidadeTotalController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: isEdit
                                  ? 'Quantidade total'
                                  : 'Quantidade total inicial *',
                              prefixIcon: const Icon(Icons.numbers_outlined),
                              helperText: isEdit
                                  ? 'Para alterar quantidades, use movimentação'
                                  : null,
                            ),
                            readOnly: isEdit,
                            validator: (value) {
                              final qtd = parseIntValue(value ?? '');

                              if (qtd == null || qtd < 1) {
                                return 'Informe uma quantidade válida';
                              }

                              return null;
                            },
                          ),

                        if (isConsumivel)
                          TextFormField(
                            controller: estoqueMinimoController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Estoque mínimo',
                              prefixIcon: Icon(Icons.warning_amber_outlined),
                            ),
                          ),

                        const SizedBox(height: 14),

                        SwitchListTile(
                          value: controlaEstoque,
                          activeColor: AppColors.verde,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Controlar estoque',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          subtitle: Text(
                            controlaEstoque ? 'Ativado' : 'Desativado',
                            style: TextStyle(
                              color: textColor.withValues(alpha: 0.60),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() => controlaEstoque = value);
                          },
                        ),

                        const SizedBox(height: 18),

                        _SectionTitle(
                          icon: Icons.payments_outlined,
                          title: 'Custos',
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: custoMedioController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Custo médio',
                            prefixIcon: Icon(Icons.calculate_outlined),
                          ),
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: custoUltimoController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Último custo',
                            prefixIcon: Icon(Icons.attach_money),
                          ),
                        ),

                        const SizedBox(height: 18),

                        _SectionTitle(
                          icon: Icons.notes_outlined,
                          title: 'Extras',
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: descricaoController,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Descrição',
                            prefixIcon: Icon(Icons.description_outlined),
                          ),
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: observacoesController,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Observações',
                            prefixIcon: Icon(Icons.sticky_note_2_outlined),
                          ),
                        ),

                        const SizedBox(height: 14),

                        SwitchListTile(
                          value: ativo,
                          activeColor: AppColors.verde,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            ativo ? 'Item ativo' : 'Item inativo',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() => ativo = value);
                          },
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: controller.loading ? null : salvar,
                            icon: controller.loading
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : Icon(isEdit ? Icons.save_outlined : Icons.add),
                            label: Text(isEdit ? 'Salvar alterações' : 'Criar item'),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.verde),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: isDark ? Colors.white : AppColors.textColor,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}