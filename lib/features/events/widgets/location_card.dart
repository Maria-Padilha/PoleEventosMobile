import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class LocationCard extends StatelessWidget {
  const LocationCard({
    super.key,
    required this.localizacao,
    required this.onEdit,
  });

  final dynamic localizacao;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    final nome = localizacao?['nome']?.toString() ?? 'Localização';
    final id = localizacao?['id']?.toString() ?? '-';
    final endereco = localizacao?['endereco']?.toString() ?? 'Endereço não informado';
    final numero = localizacao?['numero']?.toString();
    final bairro = localizacao?['bairro']?.toString() ?? '';
    final cidade = localizacao?['cidade']?.toString() ?? '';
    final uf = localizacao?['uf']?.toString() ?? '';
    final cep = localizacao?['cep']?.toString() ?? '-';
    final distancia = localizacao?['distancia']?.toString();

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBgCard.withValues(alpha: 0.92)
            : AppColors.bgCard.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.verde.withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.verde.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: AppColors.verde,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nome,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '#$id',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.50),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$endereco${numero != null && numero.isNotEmpty ? ', $numero' : ''}',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (bairro.isNotEmpty) bairro,
                    if (cidade.isNotEmpty || uf.isNotEmpty) '$cidade/$uf',
                  ].join(' • '),
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.65),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _LocationChip(
                      icon: Icons.local_post_office_outlined,
                      label: 'CEP $cep',
                    ),
                    if (distancia != null && distancia.isNotEmpty)
                      _LocationChip(
                        icon: Icons.route_outlined,
                        label: '$distancia km',
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Editar'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationChip extends StatelessWidget {
  const _LocationChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: AppColors.verde),
      label: Text(label),
      backgroundColor: AppColors.verde.withValues(alpha: 0.10),
      side: BorderSide(
        color: AppColors.verde.withValues(alpha: 0.18),
      ),
    );
  }
}