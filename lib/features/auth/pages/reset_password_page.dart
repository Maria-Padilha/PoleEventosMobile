import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final emailFormKey = GlobalKey<FormState>();
  final passwordFormKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmationController = TextEditingController();

  bool loading = false;
  bool exibirSenha = false;
  bool exibirConfirmarSenha = false;

  String token = '';

  bool get temToken => token.isNotEmpty && emailController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      final uri = GoRouterState.of(context).uri;

      setState(() {
        emailController.text = uri.queryParameters['email'] ?? '';
        token = uri.queryParameters['token'] ?? '';
      });
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    passwordConfirmationController.dispose();
    super.dispose();
  }

  String? validarEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) return 'O e-mail é obrigatório';
    if (!RegExp(r'.+@.+\..+').hasMatch(email)) return 'E-mail inválido';

    return null;
  }

  String? validarSenha(String? value) {
    final senha = value ?? '';

    if (senha.isEmpty) return 'A nova senha é obrigatória';
    if (senha.length < 6) return 'A senha deve ter no mínimo 6 caracteres';

    return null;
  }

  String? validarConfirmacao(String? value) {
    final confirmacao = value ?? '';

    if (confirmacao.isEmpty) return 'Confirme a nova senha';
    if (confirmacao != passwordController.text) return 'As senhas não conferem';

    return null;
  }

  Future<void> enviarEmailReset() async {
    final valid = emailFormKey.currentState?.validate() ?? false;
    if (!valid) return;

    setState(() => loading = true);

    try {
      final response = await ApiService.post(
        '/forgot-password',
        body: {
          'email': emailController.text.trim(),
        },
      );

      if (!mounted) return;

      if (!response.success) {
        mostrarMensagem(
          titulo: 'Erro ao enviar e-mail',
          mensagem: response.message.isNotEmpty
              ? response.message
              : 'Não foi possível enviar o e-mail de recuperação.',
          sucesso: false,
        );
        return;
      }

      mostrarMensagem(
        titulo: 'E-mail enviado',
        mensagem:
        'Enviamos um link de redefinição para o seu e-mail. Verifique sua caixa de entrada.',
        sucesso: true,
      );
    } catch (_) {
      if (!mounted) return;

      mostrarMensagem(
        titulo: 'Erro ao enviar e-mail',
        mensagem: 'Não foi possível enviar o e-mail de recuperação.',
        sucesso: false,
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> resetarSenha() async {
    final valid = passwordFormKey.currentState?.validate() ?? false;
    if (!valid) return;

    setState(() => loading = true);

    try {
      final response = await ApiService.post(
        '/reset-password',
        body: {
          'email': emailController.text.trim(),
          'token': token,
          'password': passwordController.text,
          'password_confirmation': passwordConfirmationController.text,
        },
      );

      if (!mounted) return;

      if (!response.success) {
        mostrarMensagem(
          titulo: 'Erro ao redefinir senha',
          mensagem: response.message.isNotEmpty
              ? response.message
              : 'Não foi possível redefinir sua senha.',
          sucesso: false,
        );
        return;
      }

      mostrarMensagem(
        titulo: 'Senha redefinida',
        mensagem:
        'Sua senha foi redefinida com sucesso. Você já pode fazer login novamente.',
        sucesso: true,
        voltarLogin: true,
      );
    } catch (_) {
      if (!mounted) return;

      mostrarMensagem(
        titulo: 'Erro ao redefinir senha',
        mensagem: 'Não foi possível redefinir sua senha.',
        sucesso: false,
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void mostrarMensagem({
    required String titulo,
    required String mensagem,
    required bool sucesso,
    bool voltarLogin = false,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            titulo,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: sucesso ? AppColors.verdeClara : Colors.redAccent,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            mensagem,
            textAlign: TextAlign.center,
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);

                  if (voltarLogin) {
                    context.go('/login');
                  }
                },
                child: const Text('OK'),
              ),
            ),
          ],
        );
      },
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
                      padding: const EdgeInsets.fromLTRB(26, 46, 26, 44),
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
                      child: temToken
                          ? _ResetarSenhaForm(
                        formKey: passwordFormKey,
                        emailController: emailController,
                        passwordController: passwordController,
                        passwordConfirmationController:
                        passwordConfirmationController,
                        loading: loading,
                        textColor: textColor,
                        exibirSenha: exibirSenha,
                        exibirConfirmarSenha: exibirConfirmarSenha,
                        validarEmail: validarEmail,
                        validarSenha: validarSenha,
                        validarConfirmacao: validarConfirmacao,
                        onSubmit: resetarSenha,
                        onToggleSenha: () {
                          setState(() => exibirSenha = !exibirSenha);
                        },
                        onToggleConfirmarSenha: () {
                          setState(
                                () => exibirConfirmarSenha =
                            !exibirConfirmarSenha,
                          );
                        },
                      )
                          : _EnviarEmailForm(
                        formKey: emailFormKey,
                        emailController: emailController,
                        loading: loading,
                        textColor: textColor,
                        validarEmail: validarEmail,
                        onSubmit: enviarEmailReset,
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

class _EnviarEmailForm extends StatelessWidget {
  const _EnviarEmailForm({
    required this.formKey,
    required this.emailController,
    required this.loading,
    required this.textColor,
    required this.validarEmail,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final bool loading;
  final Color textColor;
  final String? Function(String?) validarEmail;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeaderReset(
            icon: Icons.mark_email_unread_outlined,
            title: 'Pole Eventos',
            subtitle: 'Gestão inteligente para eventos',
            textColor: textColor,
          ),

          const SizedBox(height: 34),

          Text(
            'Esqueceu sua senha?',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Informe seu e-mail para receber o link de redefinição de senha.',
            style: TextStyle(
              color: textColor.withValues(alpha: 0.68),
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 18),

          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            style: TextStyle(color: textColor),
            decoration: const InputDecoration(
              hintText: 'E-mail',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: validarEmail,
            onFieldSubmitted: (_) => onSubmit(),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: loading ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.verdeClara,
                disabledBackgroundColor:
                AppColors.verdeClara.withValues(alpha: 0.55),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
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
                'Enviar link de recuperação',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: TextButton(
              onPressed: loading ? null : () => context.go('/login'),
              child: Text(
                'Voltar para o login',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.82),
                  decoration: TextDecoration.underline,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResetarSenhaForm extends StatelessWidget {
  const _ResetarSenhaForm({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.passwordConfirmationController,
    required this.loading,
    required this.textColor,
    required this.exibirSenha,
    required this.exibirConfirmarSenha,
    required this.validarEmail,
    required this.validarSenha,
    required this.validarConfirmacao,
    required this.onSubmit,
    required this.onToggleSenha,
    required this.onToggleConfirmarSenha,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController passwordConfirmationController;
  final bool loading;
  final Color textColor;
  final bool exibirSenha;
  final bool exibirConfirmarSenha;
  final String? Function(String?) validarEmail;
  final String? Function(String?) validarSenha;
  final String? Function(String?) validarConfirmacao;
  final VoidCallback onSubmit;
  final VoidCallback onToggleSenha;
  final VoidCallback onToggleConfirmarSenha;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeaderReset(
            icon: Icons.lock_reset_outlined,
            title: 'Pole Eventos',
            subtitle: 'Gestão inteligente para eventos',
            textColor: textColor,
          ),

          const SizedBox(height: 34),

          Text(
            'Criar nova senha',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Informe sua nova senha para concluir a recuperação.',
            style: TextStyle(
              color: textColor.withValues(alpha: 0.68),
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 18),

          TextFormField(
            controller: emailController,
            readOnly: true,
            style: TextStyle(color: textColor),
            decoration: const InputDecoration(
              hintText: 'E-mail',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: validarEmail,
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: passwordController,
            obscureText: !exibirSenha,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              hintText: 'Nova senha',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: onToggleSenha,
                icon: Icon(
                  exibirSenha
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: validarSenha,
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: passwordConfirmationController,
            obscureText: !exibirConfirmarSenha,
            textInputAction: TextInputAction.done,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              hintText: 'Confirmar nova senha',
              prefixIcon: const Icon(Icons.lock_reset_outlined),
              suffixIcon: IconButton(
                onPressed: onToggleConfirmarSenha,
                icon: Icon(
                  exibirConfirmarSenha
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: validarConfirmacao,
            onFieldSubmitted: (_) => onSubmit(),
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: loading ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.verdeClara,
                disabledBackgroundColor:
                AppColors.verdeClara.withValues(alpha: 0.55),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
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
                'Redefinir senha',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: TextButton(
              onPressed: loading ? null : () => context.go('/login'),
              child: Text(
                'Voltar para o login',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.82),
                  decoration: TextDecoration.underline,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderReset extends StatelessWidget {
  const _HeaderReset({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.textColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 94,
            height: 94,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.verdeClara.withValues(alpha: 0.11),
              border: Border.all(
                color: AppColors.verde.withValues(alpha: 0.20),
              ),
            ),
            child: Icon(
              icon,
              color: AppColors.verdeClara,
              size: 44,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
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
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.70),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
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