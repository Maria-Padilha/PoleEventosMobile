import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.evento,
    required this.onChecklist,
    required this.onEdit,
    required this.onDelete,
  });

  final dynamic evento;
  final VoidCallback onChecklist;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String statusLabel(String? status) {
    final labels = {
      'planejado': 'Planejado',
      'confirmado': 'Confirmado',
      'em_execucao': 'Em andamento',
      'em_andamento': 'Em andamento',
      'finalizado': 'Finalizado',
      'cancelado': 'Cancelado',
    };

    return labels[status] ?? status ?? 'Sem status';
  }

  Color statusColor(String? status) {
    switch (status) {
      case 'confirmado':
        return Colors.blue;
      case 'em_execucao':
      case 'em_andamento':
        return AppColors.verde;
      case 'finalizado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return '-';

    final dias = [
      'segunda-feira',
      'terça-feira',
      'quarta-feira',
      'quinta-feira',
      'sexta-feira',
      'sábado',
      'domingo',
    ];

    final meses = [
      'jan',
      'fev',
      'mar',
      'abr',
      'mai',
      'jun',
      'jul',
      'ago',
      'set',
      'out',
      'nov',
      'dez',
    ];

    return '${dias[date.weekday - 1]}, ${date.day} ${meses[date.month - 1]} ${date.year}';
  }

  String formatHour(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return '-';

    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    final status = evento?['status']?.toString();
    final color = statusColor(status);

    final cliente = evento?['cliente']?['nome']?.toString() ?? 'Não informado';
    final local = evento?['localizacao']?['nome']?.toString() ?? 'Sem nome';
    final endereco = evento?['localizacao']?['endereco']?.toString() ?? 'Endereço não informado';
    final cidade = evento?['localizacao']?['cidade']?.toString() ?? '';
    final uf = evento?['localizacao']?['uf']?.toString() ?? '';
    final pessoas = evento?['pessoas'] is List ? evento['pessoas'] as List : [];

    final googleSync = evento?['google_event_id'] != null;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBgCard.withValues(alpha: 0.92)
            : AppColors.bgCard.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: color.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  evento?['nome']?.toString() ?? 'Evento',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusLabel(status),
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Cliente: $cliente',
            style: TextStyle(
              color: textColor.withValues(alpha: 0.62),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),

          _InfoBox(
            icon: Icons.calendar_month_outlined,
            title: 'Data do Evento',
            content:
            '${formatDate(evento?['data_inicio'])} — ${formatHour(evento?['data_inicio'])}',
            subtitle:
            'Termina em ${formatDate(evento?['data_fim'])} às ${formatHour(evento?['data_fim'])}',
          ),

          if (evento?['montagem'] != null || evento?['desmontagem'] != null) ...[
            const SizedBox(height: 10),
            _InfoBox(
              icon: Icons.construction_outlined,
              title: 'Montagem / Desmontagem',
              content:
              '${formatDate(evento?['montagem'])} — ${formatHour(evento?['montagem'])}',
              subtitle:
              'Desmonta em ${formatDate(evento?['desmontagem'])} às ${formatHour(evento?['desmontagem'])}',
            ),
          ],

          const SizedBox(height: 12),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.verde,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$local\n$endereco${cidade.isNotEmpty ? ', $cidade' : ''}${uf.isNotEmpty ? '/$uf' : ''}',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.72),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MiniChip(
                icon: Icons.group_outlined,
                label: '${pessoas.length} pessoas relacionadas',
                color: Colors.blue,
              ),
              _MiniChip(
                icon: googleSync
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
                label: googleSync ? 'Google sincronizado' : 'Não sincronizado',
                color: googleSync ? Colors.green : Colors.orange,
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              IconButton.filledTonal(
                onPressed: onChecklist,
                icon: const Icon(Icons.list),
                color: Colors.orange,
              ),
              const Spacer(),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                color: Colors.blue,
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                color: Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({
    required this.icon,
    required this.title,
    required this.content,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String content;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.verde.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.verde, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.58),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.58),
                    fontSize: 12,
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

class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.10),
      side: BorderSide(
        color: color.withValues(alpha: 0.20),
      ),
    );
  }
}