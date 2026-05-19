import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../theme/theme_controller.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../theme/app_colors.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      final auth = context.read<AuthController>();

      if (auth.user == null) {
        auth.perfil();
      }

      auth.buscarStatusAssinatura();
    });
  }

  String getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return 'U';

    final parts = name.trim().split(' ');

    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final second = parts.length > 1 && parts[1].isNotEmpty ? parts[1][0] : '';

    return '$first$second'.toUpperCase();
  }

  bool getAcessoLiberado(dynamic statusAssinatura) {
    if (statusAssinatura is Map<String, dynamic>) {
      return statusAssinatura['acesso_liberado'] == true;
    }

    return true;
  }

  Future<void> logout() async {
    final auth = context.read<AuthController>();

    await auth.logout();

    if (!mounted) return;

    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeController = context.watch<ThemeController>();

    final user = auth.user;
    final initials = getInitials(user?.nome);
    final acessoLiberado = getAcessoLiberado(auth.statusAssinatura);

    // Navegação
    final location = GoRouterState.of(context).uri.path;

    int selectedIndex = 0;

    if (location.startsWith('/eventos')) {
      selectedIndex = 1;
    } else if (location.startsWith('/faturamento')) {
      selectedIndex = 2;
    } else if (location.startsWith('/configuracoes')) {
      selectedIndex = 3;
    } else {
      selectedIndex = 0;
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBgColor : AppColors.bgColor,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? AppColors.darkBgNavbar : AppColors.bgNavbar,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          'Pole Eventos',
          style: TextStyle(
            color: isDark ? Colors.white : AppColors.textColor,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Builder(
            builder: (context) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => Scaffold.of(context).openEndDrawer(),
                  child: CircleAvatar(
                    radius: 19,
                    backgroundColor: AppColors.verde.withValues(alpha: 0.12),
                    child: Text(
                      initials,
                      style: TextStyle(
                        color: isDark ? Colors.white : AppColors.textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),

      endDrawer: Drawer(
        backgroundColor: isDark ? AppColors.darkBgColor : AppColors.bgColor,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBgCard
                      : AppColors.bgColorSecondary,
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.verde.withValues(alpha: 0.16),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.verde.withValues(alpha: 0.13),
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: AppColors.verdeClara,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: auth.loading
                          ? const Text('Carregando...')
                          : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.nome ?? 'Usuário',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white
                                  : AppColors.textColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white70
                                  : AppColors.textColorSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 18, 14, 10),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 14),
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            color: isDark
                                ? Colors.white70
                                : AppColors.textColorSecondary,
                            fontSize: 13,
                          ),
                          children: [
                            const TextSpan(text: 'Bem vindo(a) - '),
                            TextSpan(
                              text: auth.tipoUsuario ?? 'usuário',
                              style: const TextStyle(
                                color: AppColors.verde,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    _MenuItem(
                      title: 'Assistir Recap',
                      icon: Icons.play_circle_outline,
                      enabled: acessoLiberado,
                      onTap: () => context.go('/recap'),
                    ),

                    _MenuItem(
                      title: 'Ativar Ajuda',
                      icon: Icons.help_outline,
                      enabled: acessoLiberado,
                      onTap: () {
                        Navigator.pop(context);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Ajuda ativada!'),
                          ),
                        );
                      },
                    ),

                    _MenuItem(
                      title: 'Configurações',
                      icon: Icons.settings_outlined,
                      enabled: acessoLiberado,
                      onTap: () => context.go('/configuracoes'),
                    ),

                    const SizedBox(height: 8),

                    Divider(
                      color: AppColors.verde.withValues(alpha: 0.16),
                    ),

                    _MenuItem(
                      title: 'Sair',
                      icon: Icons.logout,
                      enabled: true,
                      danger: true,
                      onTap: logout,
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: AppColors.verde.withValues(alpha: 0.14),
                    ),
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    themeController.toggleTheme();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Icon(
                          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                          size: 20,
                          color: isDark ? Colors.white70 : AppColors.textColor,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isDark ? 'Tema claro' : 'Tema escuro',
                            style: TextStyle(
                              color: isDark ? Colors.white : AppColors.textColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: isDark ? Colors.white54 : AppColors.textColorSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      body: widget.child,

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBgNavbar : AppColors.bgNavbar,
          border: Border(
            top: BorderSide(
              color: AppColors.verde.withValues(alpha: 0.12),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 22,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: selectedIndex,
            height: 68,
            backgroundColor: Colors.transparent,
            indicatorColor: AppColors.verde.withValues(alpha: 0.14),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (index) {
              if (index == 0) {
                context.go('/home');
              }

              if (index == 1) {
                context.go('/eventos');
              }

              if (index == 2) {
                context.go('/faturamento');
              }

              if (index == 3) {
                context.go('/configuracoes');
              }
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.event_outlined),
                selectedIcon: Icon(Icons.event_available_rounded),
                label: 'Eventos',
              ),
              NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet_rounded),
                label: 'Faturamento',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'Config.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.title,
    required this.icon,
    required this.onTap,
    this.enabled = true,
    this.danger = false,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final color = danger
        ? Colors.redAccent
        : isDark
        ? Colors.white
        : AppColors.textColor;

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: ListTile(
        enabled: enabled,
        onTap: enabled ? onTap : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        leading: Icon(
          icon,
          size: 21,
          color: color,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}