import 'package:flutter/material.dart';

/// Paleta de cores compartilhada entre detalhe e formulário manual de análise.
class AnaliseDetailPalette {
  const AnaliseDetailPalette({
    required this.valueText,
    required this.mutedText,
    required this.sectionText,
    required this.divider,
    required this.editIcon,
  });

  final Color valueText;
  final Color mutedText;
  final Color sectionText;
  final Color divider;
  final Color editIcon;

  factory AnaliseDetailPalette.of(BuildContext context) {
    final theme = Theme.of(context);
    return AnaliseDetailPalette(
      valueText: theme.colorScheme.onSurface,
      mutedText: theme.colorScheme.onSurfaceVariant,
      sectionText: theme.colorScheme.onSurface,
      divider: theme.dividerColor,
      editIcon: theme.colorScheme.primary,
    );
  }
}
