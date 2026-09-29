import 'package:flutter/material.dart';
import 'package:soloforte/features/analise/presentation/formatters/coordinate_formatter.dart';

/// Abre bottom sheet para editar um campo de análise (texto ou numérico).
Future<String?> showAnaliseFieldEditSheet({
  required BuildContext context,
  required String label,
  required String currentValue,
  required bool isText,
}) {
  final controller = TextEditingController(text: currentValue);

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 18, 20, bottomInset + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: isText
                  ? TextInputType.text
                  : const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Deixe vazio para marcar como não informado',
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () =>
                      Navigator.pop(sheetContext, controller.text.trim()),
                  child: const Text('Salvar'),
                ),
              ],
            ),
          ],
        ),
      );
    },
  ).whenComplete(() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });
  });
}

/// Edita Lat/Long combinado; retorna texto bruto ou null se cancelado.
Future<String?> showAnaliseLatLongEditSheet({
  required BuildContext context,
  required String currentValue,
}) {
  return showAnaliseFieldEditSheet(
    context: context,
    label: 'Lat/Long',
    currentValue: currentValue,
    isText: true,
  );
}

/// Valida e normaliza entrada Lat/Long; retorna null se inválido (mostra snackbar).
CoordinatePair? parseLatLongEditResult(
  BuildContext context,
  String newValue,
) {
  if (newValue.trim().isEmpty) return null;
  final coordinates = CoordinateFormatter.parseCombined(newValue);
  if (coordinates == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Informe Lat/Long no formato -10.510193, -48.315852'),
      ),
    );
    return null;
  }
  return coordinates;
}
