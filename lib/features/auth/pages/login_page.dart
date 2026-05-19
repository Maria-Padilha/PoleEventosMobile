import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../../../core/theme/app_colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final senhaController = TextEditingController();

  bool exibirSenha = false;
  bool loading = false;

  @override
  void dispose() {
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final valid = formKey.currentState?.validate() ?? false;

    if (!valid) return;

    final auth = context.read<AuthController>();

    final result = await auth.login(
      email: emailController.text.trim(),
      senha: senhaController.text,
    );

    if (!mounted) return;

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.mensagemAuth
                ? auth.mensagem
                : 'Bem-vindo(a), ${auth.user?.nome ?? auth.user?.email ?? ''}!',
          ),
          backgroundColor: AppColors.verdeClara,
        ),
      );

      if (auth.router == 'integracoes/google-calendar') {
        context.go('/google-calendar');
        return;
      }

      context.go('/home');
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.error ?? 'Erro ao realizar login'),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark ? Colors.white : AppColors.textColor;

    final cardColor = isDark
        ? AppColors.darkBgCard.withValues(alpha: 0.92)
        : AppColors.bgCard.withValues(alpha: 0.89);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: _backgroundGradient(isDark),
        ),
        child: Stack(
          children: [
            _GlowBall(
              size: 340,
              top: -120,
              left: -130,
              color: AppColors.verde.withValues(alpha: 0.35),
            ),
            _GlowBall(
              size: 390,
              bottom: -150,
              right: -150,
              color: AppColors.verdeClara.withValues(alpha: 0.30),
            ),
            _GlowBall(
              size: 260,
              top: 70,
              right: -20,
              color: AppColors.verde.withValues(alpha: 0.14),
            ),
            _GlowBall(
              size: 230,
              bottom: 110,
              left: 40,
              color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.14),
            ),

            Positioned(
              left: -42,
              top: 28,
              child: IgnorePointer(
                child: Opacity(
                  opacity: isDark ? 0.06 : 0.075,
                  child: Text(
                    'POLE',
                    style: TextStyle(
                      fontSize: 92,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -6,
                      color: textColor,
                    ),
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(26, 46, 26, 54),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.verde.withValues(alpha: 0.18),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.14),
                            blurRadius: 70,
                            offset: const Offset(0, 24),
                          ),
                        ],
                      ),
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Column(
                                children: [
                                  Container(
                                    width: 94,
                                    height: 94,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.verdeClara
                                          .withValues(alpha: 0.11),
                                      border: Border.all(
                                        color: AppColors.verde
                                            .withValues(alpha: 0.20),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.event_available_rounded,
                                      color: AppColors.verdeClara,
                                      size: 44,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Pole Eventos',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Gestão inteligente para eventos',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: textColor.withValues(alpha: 0.70),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 34),

                            Text(
                              'Login',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 18),

                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              style: TextStyle(color: textColor),
                              decoration: const InputDecoration(
                                hintText: 'E-mail',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (value) {
                                final email = value?.trim() ?? '';

                                if (email.isEmpty) {
                                  return 'O e-mail é obrigatório';
                                }

                                final emailRegex = RegExp(r'.+@.+\..+');

                                if (!emailRegex.hasMatch(email)) {
                                  return 'E-mail inválido';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            TextFormField(
                              controller: senhaController,
                              obscureText: !exibirSenha,
                              textInputAction: TextInputAction.done,
                              style: TextStyle(color: textColor),
                              onFieldSubmitted: (_) => login(),
                              decoration: InputDecoration(
                                hintText: 'Senha',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      exibirSenha = !exibirSenha;
                                    });
                                  },
                                  icon: Icon(
                                    exibirSenha
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                final senha = value ?? '';

                                if (senha.isEmpty) {
                                  return 'A senha é obrigatória';
                                }

                                if (senha.length < 6) {
                                  return 'A senha deve ter no mínimo 6 caracteres';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 8),

                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  context.push('/resetar-senha');
                                },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 0,
                                    vertical: 8,
                                  ),
                                ),
                                child: Text(
                                  'Esqueceu sua senha?',
                                  style: TextStyle(
                                    color: textColor.withValues(alpha: 0.82),
                                    decoration: TextDecoration.underline,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: loading ? null : login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.verdeClara,
                                  disabledBackgroundColor:
                                  AppColors.verdeClara.withValues(alpha: 0.55),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 0,
                                  shadowColor:
                                  AppColors.verdeClara.withValues(alpha: 0.20),
                                ),
                                child: loading
                                    ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                    : const Text(
                                  'Entrar',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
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

class _GlowBall extends StatelessWidget {
  const _GlowBall({
    required this.size,
    required this.color,
    this.top,
    this.left,
    this.right,
    this.bottom,
  });

  final double size;
  final Color color;
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color,
                blurRadius: 95,
                spreadRadius: 35,
              ),
            ],
          ),
        ),
      ),
    );
  }
}