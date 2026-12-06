import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/features/analise/domain/validation/analise_data_contract.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_manual_form_widget.dart';

Future<void> _setLargeSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 5200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Map<String, dynamic> _baseFields({
  String talhao = 'T-01',
  String profundidade = '0-20',
  String phCaCl2 = '5.4',
  String k = '0.31',
}) {
  return {
    'talhao': talhao,
    'numeroAmostra': 'A-01',
    'cultura': 'Soja',
    'profundidade': profundidade,
    'phCaCl2': phCaCl2,
    'k': k,
    'ca': '3.1',
    'mg': '1.2',
    'latitude': '',
    'longitude': '',
    'descricaoLocal': '',
  };
}

Future<void> _pumpForm(
  WidgetTester tester, {
  required String laboratorio,
  required Map<String, dynamic> fields,
  void Function(String campo, String valor)? onCampoChanged,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: AnaliseManualFormWidget(
            fields: fields,
            derivados: const {},
            onCampoChanged: onCampoChanged ?? (_, __) {},
            laboratorio: laboratorio,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('AnaliseManualFormWidget - render por laboratório', () {
    testWidgets('Sellar exibe pH Água, S 20-40 e Níquel', (tester) async {
      await _setLargeSurface(tester);
      await _pumpForm(
        tester,
        laboratorio: 'Sellar',
        fields: _baseFields(),
      );

      expect(find.text('pH Água'), findsOneWidget);
      expect(find.text('S 20-40 (mg/dm³)'), findsOneWidget);
      expect(find.text('Níquel'), findsOneWidget);
      expect(find.text('1. Identificação'), findsNothing);
    });

    testWidgets('Exata Brasil oculta S 20-40', (tester) async {
      await _setLargeSurface(tester);
      await _pumpForm(
        tester,
        laboratorio: 'Exata Brasil',
        fields: _baseFields(),
      );

      expect(find.text('P Resina (mg/dm³)'), findsOneWidget);
      expect(find.text('S 20-40 (mg/dm³)'), findsNothing);
    });

    testWidgets('IBRA oculta pH Água e mantém P Resina', (tester) async {
      await _setLargeSurface(tester);
      await _pumpForm(
        tester,
        laboratorio: 'IBRA',
        fields: _baseFields(),
      );

      expect(find.text('pH Água'), findsNothing);
      expect(find.text('P Resina (mg/dm³)'), findsOneWidget);
    });
  });

  group('AnaliseManualFormWidget - edição por bottom sheet', () {
    testWidgets('toque na linha abre sheet e propaga valor', (tester) async {
      await _setLargeSurface(tester);
      String? captured;
      await _pumpForm(
        tester,
        laboratorio: 'Sellar',
        fields: _baseFields(),
        onCampoChanged: (campo, valor) {
          if (campo == 'k') captured = valor;
        },
      );

      await tester.tap(find.byKey(const ValueKey('edit_row_k')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, '0.45');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(captured, '0.45');
    });

    testWidgets('exibe ação Ir ao mapa', (tester) async {
      await _setLargeSurface(tester);
      await _pumpForm(
        tester,
        laboratorio: 'Sellar',
        fields: _baseFields(),
      );

      expect(find.text('Ir ao mapa'), findsOneWidget);
      expect(find.text('Selecionar ponto'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('select_location_on_map')),
        findsOneWidget,
      );
    });
  });

  group('AnaliseManualFormWidget - validação visual', () {
    testWidgets('destaca campo com issue', (tester) async {
      await _setLargeSurface(tester);
      const validation = ValidationSnapshot(
        version: analiseDataContractVersion,
        labId: 'sellar',
        issues: [
          ValidationIssue(
            columnIndex: 0,
            fieldKey: 'k',
            fieldLabel: 'K',
            code: 'ERR_OUT_OF_RANGE_MAX',
            message: 'Valor acima do máximo.',
            severity: ValidationSeverity.warning,
            currentValue: '99',
          ),
        ],
        normalizedColumns: [
          <String, String>{},
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AnaliseManualFormWidget(
                fields: _baseFields(k: '99'),
                derivados: const {},
                onCampoChanged: (_, __) {},
                laboratorio: 'Sellar',
                validation: validation,
                highlightedFieldKey: 'k',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('edit_row_k')), findsOneWidget);
    });
  });
}
