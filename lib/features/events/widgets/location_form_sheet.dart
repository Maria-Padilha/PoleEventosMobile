import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/locations_controller.dart';

class LocationFormSheet extends StatefulWidget {
  const LocationFormSheet({
    super.key,
    this.localizacao,
    required this.onSaved,
  });

  final dynamic localizacao;
  final Future<void> Function() onSaved;

  @override
  State<LocationFormSheet> createState() => _LocationFormSheetState();
}

class _LocationFormSheetState extends State<LocationFormSheet> {
  final formKey = GlobalKey<FormState>();

  final nomeController = TextEditingController();
  final cepController = TextEditingController();
  final enderecoController = TextEditingController();
  final numeroController = TextEditingController();
  final bairroController = TextEditingController();
  final cidadeController = TextEditingController();
  final complementoController = TextEditingController();
  final referenciaController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final distanciaController = TextEditingController();
  final descricaoController = TextEditingController();

  String? uf;
  bool loadingCep = false;

  bool get isEdit => widget.localizacao?['id'] != null;

  final estados = const [
    'AC',
    'AL',
    'AP',
    'AM',
    'BA',
    'CE',
    'DF',
    'ES',
    'GO',
    'MA',
    'MT',
    'MS',
    'MG',
    'PA',
    'PB',
    'PR',
    'PE',
    'PI',
    'RJ',
    'RN',
    'RS',
    'RO',
    'RR',
    'SC',
    'SP',
    'SE',
    'TO',
  ];

  @override
  void initState() {
    super.initState();

    final l = widget.localizacao;

    if (l != null) {
      nomeController.text = l['nome']?.toString() ?? '';
      cepController.text = l['cep']?.toString() ?? '';
      enderecoController.text = l['endereco']?.toString() ?? '';
      numeroController.text = l['numero']?.toString() ?? '';
      bairroController.text = l['bairro']?.toString() ?? '';
      cidadeController.text = l['cidade']?.toString() ?? '';
      complementoController.text = l['complemento']?.toString() ?? '';
      referenciaController.text = l['referencia']?.toString() ?? '';
      latitudeController.text = l['latitude']?.toString() ?? '';
      longitudeController.text = l['longitude']?.toString() ?? '';
      distanciaController.text = l['distancia']?.toString() ?? '';
      descricaoController.text = l['descricao']?.toString() ?? '';

      final rawUf = l['uf']?.toString().toUpperCase();
      uf = estados.contains(rawUf) ? rawUf : null;
    }
  }

  @override
  void dispose() {
    nomeController.dispose();
    cepController.dispose();
    enderecoController.dispose();
    numeroController.dispose();
    bairroController.dispose();
    cidadeController.dispose();
    complementoController.dispose();
    referenciaController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    distanciaController.dispose();
    descricaoController.dispose();
    super.dispose();
  }

  String _cleanCep(String value) {
    return value.replaceAll(RegExp(r'\D'), '');
  }

  double? _toDoubleOrNull(String value) {
    if (value.trim().isEmpty) return null;

    final normalized = value.replaceAll(',', '.');
    final number = double.tryParse(normalized);

    return number;
  }

  Future<void> buscarCep() async {
    final cep = _cleanCep(cepController.text);

    if (cep.length != 8) return;

    setState(() => loadingCep = true);

    final controller = context.read<LocationsController>();
    final data = await controller.buscarCep(cep);

    if (!mounted) return;

    setState(() => loadingCep = false);

    if (data == null) return;

    bairroController.text =
        data['bairro']?.toString() ?? bairroController.text;

    cidadeController.text =
        data['localidade']?.toString() ??
            data['cidade']?.toString() ??
            cidadeController.text;

    enderecoController.text =
        data['logradouro']?.toString() ??
            data['endereco']?.toString() ??
            enderecoController.text;

    final cepUf = data['uf']?.toString().toUpperCase();

    if (cepUf != null && estados.contains(cepUf)) {
      setState(() => uf = cepUf);
    }

    complementoController.text =
        data['complemento']?.toString() ?? complementoController.text;
  }

  Map<String, dynamic> montarPayload() {
    return {
      'nome': nomeController.text.trim().isEmpty
          ? null
          : nomeController.text.trim(),
      'descricao': descricaoController.text.trim().isEmpty
          ? null
          : descricaoController.text.trim(),
      'tipo': 'evento',
      'cep': _cleanCep(cepController.text),
      'endereco': enderecoController.text.trim(),
      'numero': numeroController.text.trim().isEmpty
          ? null
          : numeroController.text.trim(),
      'bairro': bairroController.text.trim().isEmpty
          ? null
          : bairroController.text.trim(),
      'cidade': cidadeController.text.trim(),
      'uf': uf,
      'complemento': complementoController.text.trim().isEmpty
          ? null
          : complementoController.text.trim(),
      'referencia': referenciaController.text.trim().isEmpty
          ? null
          : referenciaController.text.trim(),
      'latitude': _toDoubleOrNull(latitudeController.text),
      'longitude': _toDoubleOrNull(longitudeController.text),
      'distancia': _toDoubleOrNull(distanciaController.text),
    };
  }

  Future<void> salvar() async {
    final valid = formKey.currentState?.validate() ?? false;

    if (!valid) return;

    final controller = context.read<LocationsController>();

    bool success;

    final payload = montarPayload();

    if (isEdit) {
      success = await controller.atualizarLocalizacao(
        int.parse('${widget.localizacao['id']}'),
        payload,
      );
    } else {
      success = await controller.cadastrarLocalizacao(payload);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? controller.successMessage
              : controller.errorMessage,
        ),
        backgroundColor: success ? AppColors.verde : Colors.red,
      ),
    );

    if (success) {
      await widget.onSaved();

      if (!mounted) return;
      Navigator.pop(context);
    }
  }

  Future<void> deletar() async {
    if (!isEdit) return;

    final controller = context.read<LocationsController>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir localização'),
          content: Text(
            'Tem certeza que deseja excluir "${nomeController.text.isEmpty ? 'esta localização' : nomeController.text}"?',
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

    final success = await controller.deletarLocalizacao(
      int.parse('${widget.localizacao['id']}'),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? controller.successMessage
              : controller.errorMessage,
        ),
        backgroundColor: success ? AppColors.verde : Colors.red,
      ),
    );

    if (success) {
      await widget.onSaved();

      if (!mounted) return;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LocationsController>();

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
                        isEdit
                            ? Icons.edit_location_alt_outlined
                            : Icons.add_location_alt_outlined,
                        color: AppColors.verde,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEdit
                            ? 'Editar localização'
                            : 'Cadastrar localização',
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
                        const SizedBox(height: 10),

                        TextFormField(
                          controller: nomeController,
                          decoration: const InputDecoration(
                            labelText: 'Nome',
                            prefixIcon: Icon(Icons.location_city_outlined),
                          ),
                        ),

                        const SizedBox(height: 14),

                        _SectionTitle(
                          icon: Icons.map_outlined,
                          title: 'Endereço',
                        ),

                        const SizedBox(height: 10),

                        TextFormField(
                          controller: cepController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'CEP',
                            prefixIcon: const Icon(Icons.local_post_office_outlined),
                            suffixIcon: loadingCep
                                ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                                : IconButton(
                              onPressed: buscarCep,
                              icon: const Icon(Icons.search),
                            ),
                          ),
                          onEditingComplete: buscarCep,
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: enderecoController,
                          decoration: const InputDecoration(
                            labelText: 'Endereço *',
                            prefixIcon: Icon(Icons.signpost_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe o endereço';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: numeroController,
                          decoration: const InputDecoration(
                            labelText: 'Número',
                            prefixIcon: Icon(Icons.numbers),
                          ),
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: bairroController,
                          decoration: const InputDecoration(
                            labelText: 'Bairro',
                            prefixIcon: Icon(Icons.location_searching_outlined),
                          ),
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: cidadeController,
                          decoration: const InputDecoration(
                            labelText: 'Cidade *',
                            prefixIcon: Icon(Icons.apartment_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe a cidade';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<String>(
                          value: uf,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'UF *',
                            prefixIcon: Icon(Icons.flag_outlined),
                          ),
                          items: estados.map((estado) {
                            return DropdownMenuItem(
                              value: estado,
                              child: Text(estado),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => uf = value);
                          },
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe a UF';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: complementoController,
                          decoration: const InputDecoration(
                            labelText: 'Complemento',
                            prefixIcon: Icon(Icons.add_home_work_outlined),
                          ),
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: referenciaController,
                          decoration: const InputDecoration(
                            labelText: 'Referência',
                            prefixIcon: Icon(Icons.near_me_outlined),
                          ),
                        ),

                        const SizedBox(height: 18),

                        _SectionTitle(
                          icon: Icons.route_outlined,
                          title: 'Distância',
                        ),

                        const SizedBox(height: 10),

                        TextFormField(
                          controller: latitudeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Latitude',
                            prefixIcon: Icon(Icons.my_location_outlined),
                          ),
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: longitudeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Longitude',
                            prefixIcon: Icon(Icons.explore_outlined),
                          ),
                        ),

                        const SizedBox(height: 14),

                        TextFormField(
                          controller: distanciaController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Distância (km)',
                            prefixIcon: Icon(Icons.route),
                          ),
                        ),

                        const SizedBox(height: 18),

                        _SectionTitle(
                          icon: Icons.notes_outlined,
                          title: 'Extras',
                        ),

                        const SizedBox(height: 10),

                        TextFormField(
                          controller: descricaoController,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Descrição',
                            prefixIcon: Icon(Icons.description_outlined),
                          ),
                        ),

                        const SizedBox(height: 24),

                        Row(
                          children: [
                            if (isEdit)
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed:
                                  controller.loading ? null : deletar,
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Excluir'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                  ),
                                ),
                              ),
                            if (isEdit) const SizedBox(width: 10),
                            Expanded(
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
                                label: Text(
                                  isEdit
                                      ? 'Salvar'
                                      : 'Cadastrar',
                                ),
                              ),
                            ),
                          ],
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
        Icon(
          icon,
          size: 18,
          color: AppColors.verde,
        ),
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