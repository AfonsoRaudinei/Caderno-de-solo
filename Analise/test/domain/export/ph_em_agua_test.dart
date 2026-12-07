import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/domain/export/disponibilidade_nutrientes_calculator.dart';

void main() {
  test('pH em água medido tem prioridade sobre CaCl2', () {
    final ph = PhEmAgua.de(agua: 6.1, cacl2: 5.2)!;
    expect(ph.valor, 6.1);
    expect(ph.descricao, 'em água');
  });

  test('só CaCl2: soma 0,6 antes de ler o radar', () {
    final ph = PhEmAgua.de(cacl2: 5.84)!;
    expect(ph.valor, closeTo(6.44, 1e-9));
    expect(ph.descricao, 'em água, estimado: CaCl2 5,8 + 0,6');

    final eixos = {
      for (final e in DisponibilidadeNutrientesCalculator.calcular(ph.valor))
        e.id: e.value.round(),
    };
    expect(eixos, {
      'bases': 100,
      'p': 99,
      'micros': 61,
      'al': 6,
      'moCl': 74,
      'nsb': 99,
    });
  });

  test('sem água nem CaCl2 não há pH para o radar', () {
    expect(PhEmAgua.de(), isNull);
  });
}
