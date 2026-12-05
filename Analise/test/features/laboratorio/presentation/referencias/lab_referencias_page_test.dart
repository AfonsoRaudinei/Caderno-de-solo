import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/features/laboratorio/presentation/referencias/lab_referencias_page.dart';

void main() {
  testWidgets('Referências diz o que cada linha entrega', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LabReferenciasPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Referências técnicas'), findsOneWidget);
    expect(
      find.text('Fonte, ano e fórmula de cada cálculo.'),
      findsOneWidget,
    );
    expect(find.text('Tabelas agronômicas'), findsOneWidget);
    expect(find.text('Faixas que classificam o número.'), findsOneWidget);
    expect(find.text('Absorção de nutrientes'), findsOneWidget);
    expect(
      find.text('O que a cultura retira, por tonelada.'),
      findsOneWidget,
    );
  });
}
