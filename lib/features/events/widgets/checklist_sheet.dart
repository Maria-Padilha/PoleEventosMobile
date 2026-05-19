import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/events_controller.dart';

class ChecklistSheet extends StatefulWidget {
  const ChecklistSheet({
    super.key,
    required this.evento,
  });

  final dynamic evento;

  @override
  State<ChecklistSheet> createState() => _ChecklistSheetState();
}

class _ChecklistSheetState extends State<ChecklistSheet> {
  List<dynamic> itens = [];
  bool loading = false;

  int get eventoId => int.tryParse('${widget.evento?['id']}') ?? 0;

  int get percent {
    if (itens.isEmpty) return 0;

    final ok = itens.where((item) => item['status'] == 'ok').length;

    return ((ok / itens.length) * 100).round();
  }

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() => loading = true);

    final controller = context.read<EventsController>();
    final result = await controller.carregarChecklist(eventoId);

    if (!mounted) return;

    setState(() {
      itens = result;
      loading = false;
    });
  }

  Future<void> gerar() async {
    setState(() => loading = true);

    final controller = context.read<EventsController>();
    final result = await controller.gerarChecklist(eventoId);

    if (!mounted) return;

    setState(() {
      itens = result;
      loading = false;
    });
  }

  Future<void> salvar() async {
    setState(() => loading = true);

    final controller = context.read<EventsController>();

    final success = await controller.salvarChecklist(
      eventoId: eventoId,
      itens: itens,
    );

    if (!mounted) return;

    setState(() => loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Checklist salvo com sucesso!' : controller.errorMessage,
        ),
        backgroundColor: success ? AppColors.verde : Colors.red,
      ),
    );

    if (success) {
      Navigator.pop(context);
    }
  }

  void toggle(dynamic item) {
    setState(() {
      item['status'] = item['status'] == 'ok' ? 'pendente' : 'ok';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.55,
      maxChildSize: 0.94,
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
                    const CircleAvatar(
                      backgroundColor: Color(0x2210939B),
                      child: Icon(
                        Icons.list,
                        color: AppColors.verde,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Checklist do Evento',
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Progresso',
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.65),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$percent%',
                          style: const TextStyle(
                            color: AppColors.verde,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: percent / 100,
                      minHeight: 9,
                      borderRadius: BorderRadius.circular(999),
                      backgroundColor: AppColors.verde.withValues(alpha: 0.12),
                      valueColor: const AlwaysStoppedAnimation(AppColors.verde),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : itens.isEmpty
                    ? _EmptyChecklist(onGenerate: gerar)
                    : ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  itemCount: itens.length,
                  itemBuilder: (context, index) {
                    final item = itens[index];
                    final ok = item['status'] == 'ok';

                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => toggle(item),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: ok
                              ? Colors.green.withValues(alpha: 0.10)
                              : AppColors.verde.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: ok
                                ? Colors.green.withValues(alpha: 0.25)
                                : AppColors.verde.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: ok,
                              activeColor: AppColors.verde,
                              onChanged: (_) => toggle(item),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['nome']?.toString() ?? 'Item',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${item['codigo'] ?? '—'} • Qtd: ${item['quantidade'] ?? 0}',
                                    style: TextStyle(
                                      color: textColor.withValues(
                                        alpha: 0.58,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Chip(
                              label: Text(ok ? 'OK' : 'Pendente'),
                              backgroundColor: ok
                                  ? Colors.green.withValues(alpha: 0.12)
                                  : Colors.grey.withValues(alpha: 0.14),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (!loading)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: gerar,
                            icon: const Icon(Icons.auto_fix_high),
                            label: Text(
                              itens.isEmpty ? 'Gerar checklist' : 'Atualizar',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: itens.isEmpty ? null : salvar,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Salvar'),
                          ),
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

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist({
    required this.onGenerate,
  });

  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.list, size: 54),
            const SizedBox(height: 12),
            const Text(
              'Checklist ainda não gerado',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Gere a lista com os itens do evento para acompanhar a separação.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onGenerate,
              icon: const Icon(Icons.auto_fix_high),
              label: const Text('Gerar checklist'),
            ),
          ],
        ),
      ),
    );
  }
}