import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/locations_controller.dart';

class EventFormSheet extends StatefulWidget {
  const EventFormSheet({
    super.key,
    this.evento,
    required this.onSave,
  });

  final dynamic evento;
  final Future<void> Function(Map<String, dynamic> payload) onSave;

  @override
  State<EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends State<EventFormSheet> {
  final formKey = GlobalKey<FormState>();

  final nomeController = TextEditingController();
  final descricaoController = TextEditingController();
  final tipoEventoController = TextEditingController();
  final receitaController = TextEditingController();
  final despesaController = TextEditingController();

  String status = 'planejado';
  int? localizacaoId;

  DateTime? dataInicio;
  DateTime? dataFim;
  DateTime? montagem;
  DateTime? desmontagem;

  bool loading = false;

  bool get isEdit => widget.evento?['id'] != null;

  @override
  void initState() {
    super.initState();

    final e = widget.evento;

    Future.microtask(() {
      final locationsController = context.read<LocationsController>();

      if (locationsController.enderecos.isEmpty) {
        locationsController.buscarLocalizacoesEvento();
      }
    });

    if (e != null) {
      nomeController.text = e['nome']?.toString() ?? '';
      descricaoController.text = e['descricao']?.toString() ?? '';
      tipoEventoController.text = e['tipo_evento']?.toString() ?? '';
      status = e['status']?.toString() ?? 'planejado';
      localizacaoId = int.tryParse(
        '${e['localizacao_id'] ?? e['localizacao']?['id'] ?? ''}',
      );

      dataInicio = _parseDate(e['data_inicio']);
      dataFim = _parseDate(e['data_fim']);
      montagem = _parseDate(e['montagem']);
      desmontagem = _parseDate(e['desmontagem']);

      final financeiro = e['financeiro'];
      if (financeiro is Map<String, dynamic>) {
        receitaController.text =
            financeiro['receita_prevista']?.toString() ?? '';
        despesaController.text =
            financeiro['despesa_manual_prevista']?.toString() ?? '';
      }
    }
  }

  @override
  void dispose() {
    nomeController.dispose();
    descricaoController.dispose();
    tipoEventoController.dispose();
    receitaController.dispose();
    despesaController.dispose();
    super.dispose();
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  String? _toApiDate(DateTime? value) {
    if (value == null) return null;

    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}T'
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
  }

  double _toDouble(String value) {
    return double.tryParse(
      value.replaceAll('.', '').replaceAll(',', '.'),
    ) ??
        0;
  }

  Future<void> _pickDate({
    required DateTime? currentValue,
    required void Function(DateTime value) onSelected,
  }) async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: currentValue ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: currentValue != null
          ? TimeOfDay(hour: currentValue.hour, minute: currentValue.minute)
          : TimeOfDay.now(),
    );

    if (time == null) return;

    onSelected(
      DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  String _formatDate(DateTime? value) {
    if (value == null) return 'Selecionar';

    return '${value.day.toString().padLeft(2, '0')}/'
        '${value.month.toString().padLeft(2, '0')}/'
        '${value.year} às '
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
  }

  Future<void> salvar() async {
    final valid = formKey.currentState?.validate() ?? false;
    if (!valid) return;

    setState(() => loading = true);

    final payload = {
      'nome': nomeController.text.trim(),
      'descricao': descricaoController.text.trim().isEmpty
          ? null
          : descricaoController.text.trim(),
      'status': status,
      'tipo_evento': tipoEventoController.text.trim().isEmpty
          ? null
          : tipoEventoController.text.trim(),
      'data_inicio': _toApiDate(dataInicio),
      'data_fim': _toApiDate(dataFim),
      'montagem': _toApiDate(montagem),
      'desmontagem': _toApiDate(desmontagem),
      'origem_cadastro': widget.evento?['origem_cadastro'] ?? 'sistema',
      'cadastro_completo': true,
      'localizacao_id': localizacaoId,
      'cliente_id': widget.evento?['cliente_id'],
      'pessoas': widget.evento?['pessoas'] ?? [],
      'kits': widget.evento?['kits'] ?? [],
      'itens_avulsos': widget.evento?['itens_avulsos'] ?? [],
      'financeiro': {
        'status': widget.evento?['financeiro']?['status'] ?? 'aberto',
        'receita_prevista': _toDouble(receitaController.text),
        'despesa_manual_prevista': _toDouble(despesaController.text),
        'despesa_prevista': _toDouble(despesaController.text),
        'observacoes': widget.evento?['financeiro']?['observacoes'],
        'conta_receita_id': widget.evento?['financeiro']?['conta_receita_id'],
        'conta_despesa_id': widget.evento?['financeiro']?['conta_despesa_id'],
      },
    };

    await widget.onSave(payload);

    if (!mounted) return;

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.70,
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
                        isEdit ? Icons.edit_note : Icons.add_box_outlined,
                        color: AppColors.verde,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEdit ? 'Atualizar evento' : 'Cadastrar evento',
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
                        TextFormField(
                          controller: nomeController,
                          decoration: const InputDecoration(
                            labelText: 'Nome do evento *',
                            prefixIcon: Icon(Icons.title),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe o nome do evento';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          value: status,
                          decoration: const InputDecoration(
                            labelText: 'Status *',
                            prefixIcon: Icon(Icons.flag_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'planejado',
                              child: Text('Planejado'),
                            ),
                            DropdownMenuItem(
                              value: 'confirmado',
                              child: Text('Confirmado'),
                            ),
                            DropdownMenuItem(
                              value: 'em_execucao',
                              child: Text('Em execução'),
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
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Descrição',
                            prefixIcon: Icon(Icons.notes_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: tipoEventoController,
                          decoration: const InputDecoration(
                            labelText: 'Tipo do evento',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                        ),

                        const SizedBox(height: 14),

                        Consumer<LocationsController>(
                          builder: (context, locationsController, _) {
                            final localizacoes = locationsController.enderecos;

                            return DropdownButtonFormField<int>(
                              value: localizacaoId,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Localização',
                                prefixIcon: const Icon(Icons.location_on_outlined),
                                suffixIcon: locationsController.loading
                                    ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                )
                                    : IconButton(
                                  onPressed: () {
                                    locationsController.buscarLocalizacoesEvento();
                                  },
                                  icon: const Icon(Icons.refresh),
                                ),
                              ),
                              items: localizacoes.map<DropdownMenuItem<int>>((local) {
                                final id = int.tryParse('${local['id']}');

                                final nome = local['nome']?.toString() ?? 'Sem nome';
                                final cidade = local['cidade']?.toString() ?? '';
                                final uf = local['uf']?.toString() ?? '';

                                return DropdownMenuItem<int>(
                                  value: id,
                                  child: Text(
                                    '$nome${cidade.isNotEmpty ? ' • $cidade/$uf' : ''}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).where((item) => item.value != null).toList(),
                              onChanged: (value) {
                                setState(() {
                                  localizacaoId = value;
                                });
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 18),

                        _DateButton(
                          label: 'Início *',
                          value: _formatDate(dataInicio),
                          icon: Icons.calendar_month_outlined,
                          onTap: () {
                            _pickDate(
                              currentValue: dataInicio,
                              onSelected: (value) {
                                setState(() => dataInicio = value);
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _DateButton(
                          label: 'Fim',
                          value: _formatDate(dataFim),
                          icon: Icons.event_busy_outlined,
                          onTap: () {
                            _pickDate(
                              currentValue: dataFim,
                              onSelected: (value) {
                                setState(() => dataFim = value);
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _DateButton(
                          label: 'Montagem',
                          value: _formatDate(montagem),
                          icon: Icons.construction_outlined,
                          onTap: () {
                            _pickDate(
                              currentValue: montagem,
                              onSelected: (value) {
                                setState(() => montagem = value);
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _DateButton(
                          label: 'Desmontagem',
                          value: _formatDate(desmontagem),
                          icon: Icons.handyman_outlined,
                          onTap: () {
                            _pickDate(
                              currentValue: desmontagem,
                              onSelected: (value) {
                                setState(() => desmontagem = value);
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 18),

                        TextFormField(
                          controller: receitaController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Receita prevista',
                            prefixIcon: Icon(Icons.trending_up),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: despesaController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Despesa prevista',
                            prefixIcon: Icon(Icons.trending_down),
                          ),
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: loading ? null : salvar,
                            icon: loading
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Icon(Icons.save_outlined),
                            label: Text(
                              isEdit ? 'Salvar alterações' : 'Cadastrar',
                            ),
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

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
        ),
        child: Text(value),
      ),
    );
  }
}