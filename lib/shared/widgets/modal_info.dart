import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum ModalInfoType {
  sucesso,
  erro,
  aviso,
  info,
}

class ModalInfo extends StatelessWidget {
  const ModalInfo({
    super.key,
    required this.title,
    required this.message,
    this.type = ModalInfoType.info,
    this.confirmText = 'OK',
    this.child,
    this.onConfirm,
  });

  final String title;
  final String message;
  final ModalInfoType type;
  final String confirmText;
  final Widget? child;
  final VoidCallback? onConfirm;

  IconData get icon {
    switch (type) {
      case ModalInfoType.sucesso:
        return Icons.check_circle_outline;
      case ModalInfoType.erro:
        return Icons.cancel_outlined;
      case ModalInfoType.aviso:
        return Icons.warning_amber_rounded;
      case ModalInfoType.info:
        return Icons.info_outline;
    }
  }

  Color get color {
    switch (type) {
      case ModalInfoType.sucesso:
        return Colors.green;
      case ModalInfoType.erro:
        return Colors.red;
      case ModalInfoType.aviso:
        return Colors.orange;
      case ModalInfoType.info:
        return AppColors.verdeClara;
    }
  }

  static Future<void> show(
      BuildContext context, {
        required String title,
        required String message,
        ModalInfoType type = ModalInfoType.info,
        Widget? child,
        VoidCallback? onConfirm,
      }) {
    return showDialog(
      context: context,
      builder: (_) {
        return ModalInfo(
          title: title,
          message: message,
          type: type,
          child: child,
          onConfirm: onConfirm,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textColor;

    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkBgColor : AppColors.bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      contentPadding: const EdgeInsets.fromLTRB(22, 24, 22, 10),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.78),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          if (child != null) ...[
            const SizedBox(height: 16),
            child!,
          ],
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(22, 4, 22, 18),
      actions: [
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton(
            onPressed: onConfirm ?? () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: Text(confirmText),
          ),
        ),
      ],
    );
  }
}