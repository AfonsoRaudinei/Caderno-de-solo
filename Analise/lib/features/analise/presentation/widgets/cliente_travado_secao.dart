import 'package:flutter/material.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/core/theme/app_theme.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';
import 'package:soloforte/core/widgets/app_visual_components.dart';

/// Cliente pré-vinculado (somente leitura) com ícone de cadeado.
class ClienteTravadoSecao extends StatelessWidget {
  const ClienteTravadoSecao({
    super.key,
    required this.nome,
    this.label = 'Cliente',
  });

  final String nome;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final displayName = nome.trim().isEmpty ? 'Cliente sem nome' : nome.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: AppTextStyles.label.copyWith(color: palette.textPrimary),
        ),
        const SizedBox(height: AppDimens.sm),
        AppSurface(
          showBorder: true,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.md,
            vertical: AppDimens.sm,
          ),
          child: Row(
            children: [
              Icon(Icons.lock_outline, size: 18, color: palette.textSecondary),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                child: Text(
                  displayName,
                  style:
                      AppTextStyles.body.copyWith(color: palette.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
