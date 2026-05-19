import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';

class EventsHomePage extends StatelessWidget {
  const EventsHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    final options = [
      _EventOption(
        title: 'Eventos',
        description: 'Gerencie seus eventos, visualize detalhes e acompanhe status.',
        icon: Icons.event_available_rounded,
        gradient: const LinearGradient(
          colors: [Color(0xFF7B2FF7), Color(0xFF4285F4)],
        ),
        route: '/eventos/lista',
      ),
      _EventOption(
        title: 'Localizações',
        description: 'Gerencie os locais onde seus eventos acontecem.',
        icon: Icons.location_on_rounded,
        gradient: const LinearGradient(
          colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
        ),
        route: '/eventos/localizacoes',
      ),
    ];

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
        child: SingleChildScrollView(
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
                'Escolha o que deseja gerenciar',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.70),
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 22),
              ...options.map(
                    (op) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _OptionCard(
                    option: op,
                    onTap: () => context.go(op.route),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.onTap,
  });

  final _EventOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkBgCard.withValues(alpha: 0.92)
              : AppColors.bgCard.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.verde.withValues(alpha: 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.055),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                gradient: option.gradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                option.icon,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    option.description,
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.62),
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.verde,
            ),
          ],
        ),
      ),
    );
  }
}

class _EventOption {
  const _EventOption({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.route,
  });

  final String title;
  final String description;
  final IconData icon;
  final LinearGradient gradient;
  final String route;
}