import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soloforte/features/analise/application/flows/cliente_analise_entrada_actions.dart';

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
            ClienteAnaliseEntradaActions.importarPdf(
              context,
              ref,
              clienteId: clienteId,
            );
          },
          child: const Text('Importar PDF'),
        ),
        CupertinoActionSheetAction(
          onPressed: () {
            Navigator.of(sheetContext).pop();
            ClienteAnaliseEntradaActions.inserirManual(
              context,
              ref,
              clienteId: clienteId,
              clienteNome: clienteNome,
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
