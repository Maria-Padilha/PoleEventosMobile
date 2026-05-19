import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/locations_controller.dart';
import '../widgets/location_card.dart';
import '../widgets/location_form_sheet.dart';

class EventLocationsPage extends StatefulWidget {
  const EventLocationsPage({super.key});

  @override
  State<EventLocationsPage> createState() => _EventLocationsPageState();
}

class _EventLocationsPageState extends State<EventLocationsPage> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<LocationsController>().buscarLocalizacoesEvento();
    });
  }

  Future<void> abrirFormularioLocalizacao({dynamic localizacao}) async {
    final controller = context.read<LocationsController>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return LocationFormSheet(
          localizacao: localizacao,
          onSaved: controller.buscarLocalizacoesEvento,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LocationsController>();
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
          onRefresh: controller.buscarLocalizacoesEvento,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Localizações',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Locais onde seus eventos acontecem',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.70),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 18),

                TextField(
                  onChanged: controller.setSearch,
                  decoration: const InputDecoration(
                    hintText: 'Pesquisar localização...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: controller.uf,
                        decoration: const InputDecoration(labelText: 'UF'),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Todas'),
                          ),
                          ...controller.ufs.map(
                                (uf) => DropdownMenuItem<String>(
                              value: uf,
                              child: Text(uf),
                            ),
                          ),
                        ],
                        onChanged: controller.setUf,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: controller.cidade,
                        decoration: const InputDecoration(labelText: 'Cidade'),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Todas'),
                          ),
                          ...controller.cidades.map(
                                (cidade) => DropdownMenuItem<String>(
                              value: cidade,
                              child: Text(cidade),
                            ),
                          ),
                        ],
                        onChanged: controller.setCidade,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () => abrirFormularioLocalizacao(),
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: const Text('Cadastrar localização'),
                  ),
                ),
                const SizedBox(height: 14),


                const SizedBox(height: 18),

                if (controller.loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (controller.errorMessage.isNotEmpty)
                  _ErrorBox(
                    message: controller.errorMessage,
                    onRetry: controller.buscarLocalizacoesEvento,
                  )
                else if (controller.enderecosFiltrados.isEmpty)
                    const _EmptyLocations()
                  else
                    ...controller.enderecosFiltrados.map(
                          (localizacao) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: LocationCard(
                          localizacao: localizacao,
                          onEdit: () => abrirFormularioLocalizacao(
                            localizacao: localizacao,
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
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
            'Erro ao carregar localizações',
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

class _EmptyLocations extends StatelessWidget {
  const _EmptyLocations();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 60),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.location_off_outlined, size: 48),
            SizedBox(height: 12),
            Text(
              'Nenhuma localização encontrada.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}