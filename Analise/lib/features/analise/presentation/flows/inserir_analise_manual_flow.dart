import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_form_content.dart';

/// Abre o formulário manual de análise como modal, sem rota dedicada.
abstract final class InserirAnaliseManualFlow {
  InserirAnaliseManualFlow._();

  @visibleForTesting
  static Future<void> Function(
    BuildContext context,
    WidgetRef ref, {
    String? clienteIdFixo,
    String? clienteNomeFixo,
  })? executarOverride;

  static Future<void> executar(
    BuildContext context,
    WidgetRef ref, {
    String? clienteIdFixo,
    String? clienteNomeFixo,
  }) async {
    final override = executarOverride;
    if (override != null) {
      return override(
        context,
        ref,
        clienteIdFixo: clienteIdFixo,
        clienteNomeFixo: clienteNomeFixo,
      );
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final palette = sheetContext.appPalette;

        return DraggableScrollableSheet(
          initialChildSize: 0.92,
          minChildSize: 0.55,
          maxChildSize: 0.98,
          expand: false,
          builder: (_, scrollController) {
            return Material(
              color: palette.surfaceAlt,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Fechar',
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                        Expanded(
                          child: Text(
                            'Inserção manual',
                            textAlign: TextAlign.center,
                            style: Theme.of(sheetContext)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnaliseFormContent(
                      analiseInicial: null,
                      clienteIdFixo: clienteIdFixo,
                      clienteNomeFixo: clienteNomeFixo,
                      showImportAction: false,
                      onSaveSuccess: () => Navigator.of(sheetContext).pop(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
