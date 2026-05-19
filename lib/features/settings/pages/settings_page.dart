import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/settings_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      final auth = context.read<AuthController>();
      final settings = context.read<SettingsController>();

      final empresaId = _getEmpresaId(auth.user);

      if (empresaId != null) {
        settings.buscarHistoricoPagamentos(empresaId);
      }
    });
  }

  int? _getEmpresaId(dynamic user) {
    final value = user?.empresaId ?? user?.empresa_id;

    if (value == null) return null;

    return int.tryParse('$value');
  }

  String _getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return 'U';

    final parts = name.trim().split(' ');

    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final second = parts.length > 1 && parts[1].isNotEmpty ? parts[1][0] : '';

    return '$first$second'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final settings = context.watch<SettingsController>();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    final user = auth.user;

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
                'Configurações',
                style: TextStyle(
                  color: textColor,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Perfil e histórico de pagamentos',
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.70),
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 18),

              _TabSelector(
                selectedTab: selectedTab,
                onChanged: (index) {
                  setState(() => selectedTab = index);
                },
              ),

              const SizedBox(height: 18),

              if (selectedTab == 0)
                _ProfileSection(
                  user: user,
                  initials: _getInitials(user?.nome),
                )
              else
                _PaymentsSection(
                  controller: settings,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabSelector extends StatelessWidget {
  const _TabSelector({
    required this.selectedTab,
    required this.onChanged,
  });

  final int selectedTab;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.verde.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.verde.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              selected: selectedTab == 0,
              icon: Icons.account_circle_outlined,
              label: 'Perfil',
              onTap: () => onChanged(0),
            ),
          ),
          Expanded(
            child: _TabButton(
              selected: selectedTab == 1,
              icon: Icons.credit_card_outlined,
              label: 'Pagamentos',
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.verde : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : AppColors.verde,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.verde,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.user,
    required this.initials,
  });

  final dynamic user;
  final String initials;

  String formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return '-';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String value(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return '-';

    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informações do Perfil',
          style: TextStyle(
            color: textColor,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Gerencie suas informações pessoais',
          style: TextStyle(
            color: textColor.withValues(alpha: 0.64),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),

        _BaseCard(
          child: Column(
            children: [
              CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.verde,
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                value(user?.nome),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value(user?.email),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.62),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),

              _InfoTile(
                label: 'CPF/CNPJ',
                value: value(user?.cpf_cnpj ?? user?.cpf_cnpj),
                icon: Icons.badge_outlined,
              ),
              _InfoTile(
                label: 'Telefone',
                value: value(user?.telefone),
                icon: Icons.phone_outlined,
              ),
              _InfoTile(
                label: 'Data de nascimento',
                value: formatDate(user?.nascimento),
                icon: Icons.cake_outlined,
              ),
              _InfoTile(
                label: 'Localização',
                value:
                '${value(user?.cidade)}${user?.estado != null ? ', ${user?.estado}' : ''}',
                icon: Icons.location_on_outlined,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        _BaseCard(
          title: 'Endereço',
          child: Column(
            children: [
              _InfoTile(
                label: 'Endereço',
                value: value(user?.endereco),
                icon: Icons.home_outlined,
              ),
              _InfoTile(
                label: 'CEP',
                value: value(user?.cep),
                icon: Icons.local_post_office_outlined,
              ),
              _InfoTile(
                label: 'Cidade',
                value: value(user?.cidade),
                icon: Icons.apartment_outlined,
              ),
              _InfoTile(
                label: 'Estado',
                value: value(user?.estado),
                icon: Icons.map_outlined,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        _BaseCard(
          title: 'Status da Conta',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: Icon(
                  user?.master == true
                      ? Icons.workspace_premium_outlined
                      : Icons.person_outline,
                  color: Colors.white,
                  size: 18,
                ),
                label: Text(
                  user?.master == true ? 'Administrador' : 'Usuário Regular',
                ),
                backgroundColor:
                user?.master == true ? Colors.green : AppColors.verde,
                labelStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Chip(
                avatar: Icon(
                  Icons.check_circle_outline,
                  color: Colors.white,
                  size: 18,
                ),
                label: Text('Ativo'),
                backgroundColor: Colors.green,
                labelStyle: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaymentsSection extends StatelessWidget {
  const _PaymentsSection({
    required this.controller,
  });

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pagamentos',
          style: TextStyle(
            color: textColor,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Veja o histórico dos seus pagamentos',
          style: TextStyle(
            color: textColor.withValues(alpha: 0.64),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),

        _BaseCard(
          title: 'Forma de Pagamento',
          child: Chip(
            avatar: Icon(
              _paymentIcon(controller.metodoPagamento),
              color: AppColors.verde,
            ),
            label: Text(controller.metodoPagamento),
            backgroundColor: AppColors.verde.withValues(alpha: 0.10),
            side: BorderSide(
              color: AppColors.verde.withValues(alpha: 0.18),
            ),
          ),
        ),

        const SizedBox(height: 16),

        TextField(
          onChanged: controller.setSearch,
          decoration: const InputDecoration(
            hintText: 'Buscar por número, status ou valor...',
            prefixIcon: Icon(Icons.search),
          ),
        ),

        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: controller.statusFilter,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Filtrar status',
            prefixIcon: Icon(Icons.filter_alt_outlined),
          ),
          items: const [
            DropdownMenuItem(value: null, child: Text('Todos')),
            DropdownMenuItem(value: 'Pago', child: Text('Pago')),
            DropdownMenuItem(value: 'Em aberto', child: Text('Em aberto')),
            DropdownMenuItem(value: 'Vencido', child: Text('Vencido')),
            DropdownMenuItem(value: 'Cancelado', child: Text('Cancelado')),
            DropdownMenuItem(value: 'Suspenso', child: Text('Suspenso')),
            DropdownMenuItem(value: 'Trial', child: Text('Trial')),
          ],
          onChanged: controller.setStatus,
        ),

        const SizedBox(height: 16),

        if (controller.loading)
          const Padding(
            padding: EdgeInsets.only(top: 60),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (controller.errorMessage.isNotEmpty)
          _ErrorBox(message: controller.errorMessage)
        else if (controller.pagamentosFiltrados.isEmpty)
            const _EmptyPayments()
          else
            ...controller.pagamentosFiltrados.map(
                  (item) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _PaymentCard(item: item),
              ),
            ),
      ],
    );
  }

  static IconData _paymentIcon(String pagamento) {
    if (pagamento.contains('Cartão')) return Icons.credit_card_outlined;
    if (pagamento.contains('Boleto')) return Icons.qr_code_2_outlined;
    if (pagamento.contains('Pix')) return Icons.pix_outlined;
    if (pagamento.contains('Transferência')) return Icons.account_balance;
    return Icons.credit_card_off_outlined;
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.item,
  });

  final dynamic item;

  String money(dynamic value) {
    final n = double.tryParse('${value ?? 0}'.replaceAll(',', '.')) ?? 0;

    return 'R\$ ${n.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    final raw = value.toString();

    if (raw.length >= 10) {
      final parts = raw.substring(0, 10).split('-');

      if (parts.length == 3) {
        return '${parts[2]}/${parts[1]}/${parts[0]}';
      }
    }

    return '-';
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Pago':
        return Colors.teal;
      case 'Trial':
        return Colors.blue;
      case 'Em aberto':
        return Colors.cyan;
      case 'Vencido':
        return Colors.orange;
      case 'Suspenso':
        return Colors.deepOrange;
      case 'Cancelado':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  void openDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _PaymentDetailsSheet(item: item);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = item['situacao']?.toString() ?? 'Em aberto';
    final color = statusColor(status);

    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(Icons.receipt_long_outlined, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '#${item['numero']}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Chip(
                label: Text(status),
                backgroundColor: color.withValues(alpha: 0.11),
                side: BorderSide(color: color.withValues(alpha: 0.20)),
                labelStyle: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item['descricao']?.toString() ?? 'Pagamento',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          _InfoTile(
            label: 'Vencimento',
            value: formatDate(item['vencimento']),
            icon: Icons.calendar_month_outlined,
          ),
          _InfoTile(
            label: 'Valor',
            value: money(item['valor']),
            icon: Icons.payments_outlined,
          ),
          _InfoTile(
            label: 'Pagamento',
            value: item['pagamento']?.toString() ?? 'Não informado',
            icon: Icons.credit_card_outlined,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => openDetails(context),
              icon: const Icon(Icons.info_outline),
              label: const Text('Ver detalhes'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentDetailsSheet extends StatelessWidget {
  const _PaymentDetailsSheet({
    required this.item,
  });

  final dynamic item;

  String money(dynamic value) {
    final n = double.tryParse('${value ?? 0}'.replaceAll(',', '.')) ?? 0;

    return 'R\$ ${n.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    final raw = value.toString();

    if (raw.length >= 10) {
      final parts = raw.substring(0, 10).split('-');

      if (parts.length == 3) {
        return '${parts[2]}/${parts[1]}/${parts[0]}';
      }
    }

    return '-';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.68,
      minChildSize: 0.45,
      maxChildSize: 0.92,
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
                  color: Colors.grey.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 12),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0x2210939B),
                      child: Icon(
                        Icons.receipt_long_outlined,
                        color: AppColors.verde,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Detalhes da cobrança',
                        style: TextStyle(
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
                  child: Column(
                    children: [
                      _InfoTile(
                        label: 'Número',
                        value: '#${item['numero']}',
                        icon: Icons.tag,
                      ),
                      _InfoTile(
                        label: 'Vencimento',
                        value: formatDate(item['vencimento']),
                        icon: Icons.calendar_month_outlined,
                      ),
                      _InfoTile(
                        label: 'Valor',
                        value: money(item['valor']),
                        icon: Icons.payments_outlined,
                      ),
                      _InfoTile(
                        label: 'Situação',
                        value: item['situacao']?.toString() ?? '-',
                        icon: Icons.info_outline,
                      ),
                      _InfoTile(
                        label: 'Descrição',
                        value: item['descricao']?.toString() ?? '-',
                        icon: Icons.description_outlined,
                      ),
                      _InfoTile(
                        label: 'Pagamento',
                        value: item['pagamento']?.toString() ?? '-',
                        icon: Icons.credit_card_outlined,
                      ),
                      _InfoTile(
                        label: 'Observação',
                        value: item['observacao']?.toString() ?? '-',
                        icon: Icons.notes_outlined,
                      ),
                    ],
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

class _BaseCard extends StatelessWidget {
  const _BaseCard({
    required this.child,
    this.title,
  });

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBgCard.withValues(alpha: 0.92)
            : AppColors.bgCard.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.verde.withValues(alpha: 0.13),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.055),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: title == null
          ? child
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title!,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.verde.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.verde.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.verde, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.56),
                fontWeight: FontWeight.w700,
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
                color: textColor,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.18),
        ),
      ),
      child: Text(message),
    );
  }
}

class _EmptyPayments extends StatelessWidget {
  const _EmptyPayments();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 50),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.payments_outlined, size: 48),
            SizedBox(height: 12),
            Text(
              'Nenhum pagamento encontrado.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}