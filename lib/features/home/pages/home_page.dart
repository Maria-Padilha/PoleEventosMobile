import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/modal_info.dart';
import '../../auth/controllers/auth_controller.dart';
import '../models/home_module.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool modalBloqueioMostrado = false;

  final List<HomeModule> modules = const [
    HomeModule(
      title: 'Dashboard',
      description: 'Visão geral do sistema',
      details:
      'Acompanhe indicadores importantes da empresa, como eventos, faturamento, estoque e desempenho geral.',
      icon: Icons.dashboard_outlined,
      gradient: LinearGradient(
        colors: [
          Color(0xFFA18CD1),
          Color(0xFFFBC2EB),
        ],
      ),
      route: '/dashboard',
    ),
    HomeModule(
      title: 'Eventos',
      description: 'Crie e gerencie seus eventos',
      details:
      'Cadastre eventos, acompanhe datas, clientes, status, equipamentos e organização operacional.',
      icon: Icons.event_available_outlined,
      gradient: LinearGradient(
        colors: [
          Color(0xFF84FAB0),
          Color(0xFF8FD3F4),
        ],
      ),
      route: '/eventos',
    ),
    HomeModule(
      title: 'Faturamento',
      description: 'Gestão financeira e faturamento',
      details:
      'Controle receitas, despesas, contas financeiras, movimentações e acompanhe o saldo da empresa.',
      icon: Icons.payments_outlined,
      gradient: LinearGradient(
        colors: [
          Color(0xFFC2FFD8),
          Color(0xFF465EFB),
        ],
      ),
      route: '/faturamento',
    ),
    HomeModule(
      title: 'Estoque',
      description: 'Controle seu estoque de produtos',
      details:
      'Gerencie produtos, entradas, saídas, movimentações, manutenções e vínculos com eventos.',
      icon: Icons.inventory_2_outlined,
      gradient: LinearGradient(
        colors: [
          Color(0xFFF6D365),
          Color(0xFFFDA085),
        ],
      ),
      route: '/estoque',
    ),
  ];

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final auth = context.read<AuthController>();

      await auth.buscarStatusAssinatura();

      if (!mounted) return;

      final acessoLiberado = _getAcessoLiberado(auth.statusAssinatura);

      if (!acessoLiberado && !modalBloqueioMostrado) {
        modalBloqueioMostrado = true;

        ModalInfo.show(
          context,
          title: 'Acesso Bloqueado!',
          message: _getMotivoBloqueio(auth.statusAssinatura),
          type: ModalInfoType.info,
          child: _BlockedAccessDetails(
            statusAssinatura: auth.statusAssinatura,
          ),
        );
      }
    });
  }

  bool _getAcessoLiberado(dynamic statusAssinatura) {
    if (statusAssinatura is Map<String, dynamic>) {
      return statusAssinatura['acesso_liberado'] == true;
    }

    return true;
  }

  String _getMotivoBloqueio(dynamic statusAssinatura) {
    if (statusAssinatura is Map<String, dynamic>) {
      return statusAssinatura['motivo_bloqueio']?.toString() ??
          'Identificamos uma pendência na sua assinatura.';
    }

    return 'Identificamos uma pendência na sua assinatura.';
  }

  String _formatarData(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return '-';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  void _navigateTo(HomeModule module, bool acessoLiberado) {
    if (!acessoLiberado) {
      ModalInfo.show(
        context,
        title: 'Seu acesso está bloqueado',
        message: 'Regularize sua assinatura para acessar este módulo.',
        type: ModalInfoType.aviso,
      );
      return;
    }

    context.go(module.route);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;
    final acessoLiberado = _getAcessoLiberado(auth.statusAssinatura);
    final recapDisponivel = auth.recapAtivo;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: _backgroundGradient(isDark),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Menu',
                style: TextStyle(
                  color: textColor,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bem-vindo ao Pole Eventos',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.70),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),

              if (recapDisponivel) ...[
                const SizedBox(height: 22),
                _RecapBanner(
                  onTap: () => context.go('/recap'),
                ),
              ],

              if (!acessoLiberado && !auth.loading) ...[
                const SizedBox(height: 22),
                _BlockedAlert(
                  message: _getMotivoBloqueio(auth.statusAssinatura),
                ),
              ],

              const SizedBox(height: 22),

              ListView.separated(
                itemCount: modules.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final module = modules[index];

                  return _ModuleCard(
                    module: module,
                    enabled: acessoLiberado,
                    onTap: () => _navigateTo(module, acessoLiberado),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  LinearGradient _backgroundGradient(bool isDark) {
    if (isDark) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.darkBgColor,
          AppColors.darkBgColorSecondary,
          AppColors.verdeMedio,
        ],
      );
    }

    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFAF5EF),
        Color(0xFFF0E9DB),
        Color(0xFFE5DCCF),
        Color(0xFFDDD3C5),
      ],
    );
  }
}

class _RecapBanner extends StatelessWidget {
  const _RecapBanner({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkBgCard.withValues(alpha: 0.88)
              : AppColors.bgCard.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppColors.verdeClara.withValues(alpha: 0.55),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 32,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.insights_outlined,
              size: 38,
              color: textColor,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Seu Recap está pronto 🚀',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Veja o resumo dos seus últimos eventos, faturamento e fotos',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.70),
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.verdeClara,
            ),
          ],
        ),
      ),
    );
  }
}

class _BlockedAlert extends StatelessWidget {
  const _BlockedAlert({
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: Colors.redAccent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.enabled,
    required this.onTap,
  });

  final HomeModule module;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Opacity(
      opacity: enabled ? 1 : 0.52,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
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
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      gradient: module.gradient,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      module.icon,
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
                          module.title,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          module.description,
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.62),
                            fontSize: 13.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.white.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.verde.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'O que esse módulo faz?',
                      style: TextStyle(
                        color: AppColors.verde,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      module.details,
                      style: TextStyle(
                        color: textColor.withValues(alpha: 0.82),
                        fontSize: 13,
                        height: 1.38,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                height: 42,
                child: OutlinedButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Acessar Módulo'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.verde,
                    side: BorderSide(
                      color: AppColors.verde.withValues(alpha: 0.24),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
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

class _BlockedAccessDetails extends StatelessWidget {
  const _BlockedAccessDetails({
    required this.statusAssinatura,
  });

  final dynamic statusAssinatura;

  String _getValue(String key) {
    if (statusAssinatura is Map<String, dynamic>) {
      return statusAssinatura[key]?.toString() ?? '-';
    }

    return '-';
  }

  String _formatarData(String value) {
    if (value == '-') return '-';

    final date = DateTime.tryParse(value);

    if (date == null) return '-';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final status = _getValue('status_assinatura');
    final vencimento = _formatarData(_getValue('data_vencimento'));
    final bloqueadoEm = _formatarData(_getValue('bloqueado_em'));
    final motivo = _getValue('motivo_bloqueio');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        children: [
          _InfoRow(
            label: 'Status da assinatura',
            value: status,
          ),
          const Divider(),
          _InfoRow(
            label: 'Data de vencimento',
            value: vencimento,
          ),
          const Divider(),
          _InfoRow(
            label: 'Data do bloqueio',
            value: bloqueadoEm,
          ),
          const Divider(),
          _InfoRow(
            label: 'Motivo',
            value: motivo,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.white60 : Colors.black54,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.textColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}