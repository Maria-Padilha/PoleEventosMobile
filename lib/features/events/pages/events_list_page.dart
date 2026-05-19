import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/events_controller.dart';
import '../widgets/event_card.dart';

import '../widgets/event_form_sheet.dart';
import '../widgets/checklist_sheet.dart';

class EventsListPage extends StatefulWidget {
  const EventsListPage({super.key});

  @override
  State<EventsListPage> createState() => _EventsListPageState();
}

class _EventsListPageState extends State<EventsListPage> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<EventsController>().buscarEventosPaginado();
    });
  }

  final meses = const [
    DropdownMenuItem<int>(value: 1, child: Text('Janeiro')),
    DropdownMenuItem<int>(value: 2, child: Text('Fevereiro')),
    DropdownMenuItem<int>(value: 3, child: Text('Março')),
    DropdownMenuItem<int>(value: 4, child: Text('Abril')),
    DropdownMenuItem<int>(value: 5, child: Text('Maio')),
    DropdownMenuItem<int>(value: 6, child: Text('Junho')),
    DropdownMenuItem<int>(value: 7, child: Text('Julho')),
    DropdownMenuItem<int>(value: 8, child: Text('Agosto')),
    DropdownMenuItem<int>(value: 9, child: Text('Setembro')),
    DropdownMenuItem<int>(value: 10, child: Text('Outubro')),
    DropdownMenuItem<int>(value: 11, child: Text('Novembro')),
    DropdownMenuItem<int>(value: 12, child: Text('Dezembro')),
  ];

  Future<void> abrirFormulario({dynamic evento}) async {
    final controller = context.read<EventsController>();

    dynamic eventoCompleto = evento;

    if (evento?['id'] != null) {
      eventoCompleto = await controller.buscarEvento(
        int.parse('${evento['id']}'),
      );
    }

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return EventFormSheet(
          evento: eventoCompleto,
          onSave: (payload) async {
            bool success;

            if (eventoCompleto?['id'] != null) {
              success = await controller.atualizarEvento(
                int.parse('${eventoCompleto['id']}'),
                payload,
              );
            } else {
              success = await controller.cadastrarEvento(payload);
            }

            if (!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  success
                      ? 'Evento salvo com sucesso!'
                      : controller.errorMessage,
                ),
                backgroundColor: success ? AppColors.verde : Colors.red,
              ),
            );

            if (success && mounted) {
              Navigator.pop(context);
            }
          },
        );
      },
    );
  }

  Future<void> confirmarExclusao(dynamic evento) async {
    final controller = context.read<EventsController>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir evento'),
          content: Text(
            'Tem certeza que deseja excluir "${evento?['nome'] ?? 'este evento'}"?',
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

    final success = await controller.excluirEvento(
      int.parse('${evento['id']}'),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Evento excluído com sucesso!' : controller.errorMessage,
        ),
        backgroundColor: success ? AppColors.verde : Colors.red,
      ),
    );
  }

  void abrirChecklist(dynamic evento) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ChecklistSheet(evento: evento);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EventsController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
          colors: [
            AppColors.darkBgColor,
            AppColors.darkBgColorSecondary,
            AppColors.verdeMedio,
          ],
        )
            : const LinearGradient(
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
          onRefresh: () => controller.buscarEventosPaginado(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Eventos',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Gerencie seus eventos em formato de cards',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.70),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 18),

                TextField(
                  onChanged: controller.setSearch,
                  decoration: const InputDecoration(
                    hintText: 'Pesquisar por nome, cliente ou local...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: controller.status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                        ),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Todos')),
                          DropdownMenuItem(value: 'planejado', child: Text('Planejado')),
                          DropdownMenuItem(value: 'confirmado', child: Text('Confirmado')),
                          DropdownMenuItem(value: 'em_execucao', child: Text('Em andamento')),
                          DropdownMenuItem(value: 'finalizado', child: Text('Finalizado')),
                          DropdownMenuItem(value: 'cancelado', child: Text('Cancelado')),
                        ],
                        onChanged: controller.setStatus,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: controller.mes,
                        decoration: const InputDecoration(
                          labelText: 'Mês',
                        ),
                        items: [
                          const DropdownMenuItem<int>(
                            value: null,
                            child: Text('Todos'),
                          ),
                          ...meses,
                        ],
                        onChanged: controller.setMes,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () => abrirFormulario(),
                    icon: const Icon(Icons.add),
                    label: const Text('Novo Evento'),
                  ),
                ),

                if (controller.loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (controller.errorMessage.isNotEmpty)
                  _ErrorBox(
                    message: controller.errorMessage,
                    onRetry: () => controller.buscarEventosPaginado(),
                  )
                else if (controller.eventosFiltrados.isEmpty)
                    const _EmptyEvents()
                  else ...[
                      _PaginationInfo(controller: controller),
                      const SizedBox(height: 14),
                      ...controller.eventosFiltrados.map(
                            (evento) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: EventCard(
                            evento: evento,
                            onChecklist: () => abrirChecklist(evento),
                            onEdit: () => abrirFormulario(evento: evento),
                            onDelete: () => confirmarExclusao(evento),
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

class _PaginationInfo extends StatelessWidget {
  const _PaginationInfo({required this.controller});

  final EventsController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.table_rows_outlined, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Exibindo ${controller.eventosFiltrados.length} eventos de ${controller.total} totais',
            style: const TextStyle(fontSize: 13),
          ),
        ),
        DropdownButton<int>(
          value: controller.limit,
          items: const [
            DropdownMenuItem(value: 5, child: Text('5')),
            DropdownMenuItem(value: 10, child: Text('10')),
            DropdownMenuItem(value: 20, child: Text('20')),
          ],
          onChanged: (value) {
            if (value != null) controller.setLimit(value);
          },
        ),
      ],
    );
  }
}

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({required this.controller});

  final EventsController controller;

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
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        OutlinedButton.icon(
          onPressed: controller.page < controller.pageCount
              ? controller.nextPage
              : null,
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
  final VoidCallback onRetry;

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
            'Erro ao carregar eventos',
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

class _EmptyEvents extends StatelessWidget {
  const _EmptyEvents();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 60),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.auto_awesome_outlined, size: 48),
            SizedBox(height: 12),
            Text(
              'Nenhum evento encontrado.\nCrie um novo evento para começar.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}