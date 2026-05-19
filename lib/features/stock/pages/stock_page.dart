import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/stock_controller.dart';
import '../widgets/inventory_item_card.dart';

import '../widgets/inventory_item_form_sheet.dart';
import '../widgets/stock_movement_sheet.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<StockController>().buscarItensPaginado();
    });
  }

  Future<void> abrirFormulario({dynamic item}) async {
    final controller = context.read<StockController>();

    dynamic itemCompleto = item;

    if (item?['id'] != null) {
      itemCompleto = await controller.buscarItemPorId(
        int.parse('${item['id']}'),
      );
    }

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return InventoryItemFormSheet(
          item: itemCompleto,
        );
      },
    );
  }

  void abrirMovimentacao(dynamic item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StockMovementSheet(
          item: item,
        );
      },
    );
  }

  Future<void> confirmarDelete(dynamic item) async {
    final controller = context.read<StockController>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir item'),
          content: Text(
            'Tem certeza que deseja excluir "${item?['nome'] ?? 'este item'}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final success = await controller.deletarItem(
      int.parse('${item['id']}'),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? controller.successMessage : controller.errorMessage,
        ),
        backgroundColor: success ? AppColors.verde : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<StockController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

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
          onRefresh: controller.buscarItensPaginado,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Itens de Inventário',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Gerencie equipamentos e consumíveis',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.70),
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  onChanged: controller.setSearch,
                  decoration: const InputDecoration(
                    hintText: 'Pesquisar por nome, SKU ou detalhes...',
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
                          DropdownMenuItem(
                            value: 'equipamento',
                            child: Text('Equipamento'),
                          ),
                          DropdownMenuItem(
                            value: 'consumivel',
                            child: Text('Consumível'),
                          ),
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
                          DropdownMenuItem(
                            value: 'disponivel',
                            child: Text('Disponível'),
                          ),
                          DropdownMenuItem(
                            value: 'em_uso',
                            child: Text('Em uso'),
                          ),
                          DropdownMenuItem(
                            value: 'acabando',
                            child: Text('Acabando'),
                          ),
                          DropdownMenuItem(
                            value: 'sem_estoque',
                            child: Text('Sem estoque'),
                          ),
                          DropdownMenuItem(
                            value: 'manutencao',
                            child: Text('Manutenção'),
                          ),
                        ],
                        onChanged: controller.setStatus,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () => abrirFormulario(),
                    icon: const Icon(Icons.add),
                    label: const Text('Novo Item'),
                  ),
                ),

                const SizedBox(height: 20),

                if (controller.loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 70),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (controller.errorMessage.isNotEmpty)
                  _ErrorBox(
                    message: controller.errorMessage,
                    onRetry: controller.buscarItensPaginado,
                  )
                else if (controller.itensFiltrados.isEmpty)
                    const _EmptyStock()
                  else ...[
                      ...controller.itensFiltrados.map(
                            (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: InventoryItemCard(
                            item: item,
                            onEdit: () => abrirFormulario(item: item),
                            onMovement: () => abrirMovimentacao(item),
                            onDelete: () => confirmarDelete(item),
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

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({
    required this.controller,
  });

  final StockController controller;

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
            'Erro ao carregar estoque',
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

class _EmptyStock extends StatelessWidget {
  const _EmptyStock();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 60),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inventory_2_outlined, size: 50),
            SizedBox(height: 12),
            Text(
              'Nenhum item em estoque encontrado.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}