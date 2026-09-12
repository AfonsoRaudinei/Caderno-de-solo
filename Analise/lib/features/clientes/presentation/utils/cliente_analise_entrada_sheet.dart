import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soloforte/features/analise/presentation/flows/importar_analise_pdf_flow.dart';
import 'package:soloforte/features/analise/presentation/flows/inserir_analise_manual_flow.dart';

/// Action sheet iOS para escolher importação PDF ou inserção manual.
Future<void> showClienteAnaliseEntradaSheet(
  BuildContext context,
  WidgetRef ref, {
  required String clienteId,
  required String clienteNome,
}) {
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (sheetContext) => CupertinoActionSheet(
      title: const Text('Nova análise'),
      message: const Text('Escolha como adicionar a análise deste cliente.'),
      actions: [
        CupertinoActionSheetAction(
          onPressed: () {
            Navigator.of(sheetContext).pop();
            ImportarAnalisePdfFlow.executar(
              context,
              ref,
              clienteIdFixo: clienteId,
            );
          },
          child: const Text('Importar PDF'),
        ),
        CupertinoActionSheetAction(
          onPressed: () {
            Navigator.of(sheetContext).pop();
            InserirAnaliseManualFlow.executar(
              context,
              ref,
              clienteIdFixo: clienteId,
              clienteNomeFixo: clienteNome,
            );
          },
          child: const Text('Inserção Manual'),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.of(sheetContext).pop(),
        child: const Text('Cancelar'),
      ),
    ),
  );
}
