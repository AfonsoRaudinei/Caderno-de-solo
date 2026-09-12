import 'package:flutter/material.dart';
import 'package:soloforte/core/theme/app_colors.dart';

/// Diálogo de confirmação para ações destrutivas (exclusão irreversível).
///
/// Novos fluxos devem usar este helper. Usos legados em
/// [cliente_detail_screen], [cliente_form_screen] e [historico_detalhe_screen]
/// serão migrados em entrega futura (ver `docs/09_ERRORS_AND_RISKS.md`).
class AppDestructiveConfirmDialog {
  AppDestructiveConfirmDialog._();

  static Future<bool?> show(
    BuildContext context, {
    String? title,
    required String message,
    String cancelLabel = 'Cancelar',
    String confirmLabel = 'Excluir',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: title == null ? null : Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              confirmLabel,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
