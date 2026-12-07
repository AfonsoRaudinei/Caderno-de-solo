import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/domain/entities/analise_completa.dart';
import 'package:soloforte/domain/models/calibracao_profile.dart';
import 'package:soloforte/domain/usecases/calcular_recomendacao_completa_usecase.dart';
import 'package:soloforte/domain/value_objects/valor_nutriente.dart';
import 'package:soloforte/features/config/domain/entities/tabela_metricas_defaults.dart';

ValorNutriente _v(double? valor) =>
    ValorNutriente(valor: valor, analisado: valor != null);

Map<String, dynamic> _elemento(String via) => <String, dynamic>{
      'ncSolo': 0.1,
      'viasAplicacao': <String>[via],
      'viaAplicacao': via,
      'concentracaoFonte': 10,
      'eficienciaSolo': 30,
      'eficienciaFoliar': 70,
      'extracaoPlanta': 10,
      'exportacaoGraos': 5,
    };

void main() {
  final analise = AnaliseCompleta(
    id: 'a1',
    fazenda: 'F',
    produtor: 'P',
    talhao: 'T',
    cultura: 'Soja',
    laboratorio: 'Lab',
    dataCadastro: DateTime(2026, 1, 1),
    phAgua: _v(6.0),
    phSmp: _v(null),
    phCaCl2: _v(null),
    materiaOrganica: _v(2),
    argila: _v(30),
    pMehlich: _v(8),
    pResina: _v(null),
    pRem: _v(null),
    k: _v(0.2),
    ca: _v(3),
    mg: _v(1),
    al: _v(0),
    hAl: _v(2),
    na: _v(null),
    s020: _v(null),
    s2040: _v(null),
    b: _v(null),
    cu: _v(0.05),
    fe: _v(null),
    mn: _v(null),
    zn: _v(null),
    ni: _v(null),
    mo: _v(0.5),
    se: _v(null),
    co: _v(null),
  );
  final calibracao = CalibracaoProfile(
    id: 'c1',
    nome: 'Micros',
    cultura: 'Soja',
    safra: '2026/27',
    cliente: 'P',
    fazenda: 'F',
    talhao: 'T',
    observacoes: '',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
    produtividadeEsperadaTha: 4,
    parametrosCards: <String, dynamic>{
      'micros': <String, dynamic>{
        'elementos': <String, dynamic>{
          'B': _elemento('Solo'),
          'Cu': _elemento('Solo'),
          'Mo': _elemento('Solo'),
          'Co': _elemento('Foliar'),
          'Ni': _elemento('Solo'),
          'Se': _elemento('Solo'),
        },
      },
    },
  );

  test('um cartão por elemento e sem dose de solo para o que não foi lido', () {
    final micros = const CalcularRecomendacaoCompletaUsecase()
        .execute(
          analise: analise,
          calibracao: calibracao,
          tabelas: TabelaMetricasDefaults.build()
              .map((t) => t.toJson())
              .toList(growable: false),
        )
        .recomendacao!
        .micros;

    final simbolos = micros.map((m) => m.elemento).toList();
    expect(simbolos.toSet().length, simbolos.length);
    final por = {for (final m in micros) m.elemento: m};

    for (final s in ['B', 'Ni', 'Se']) {
      expect(por[s]!.analisado, isFalse, reason: s);
      expect(por[s]!.deficiente, isFalse, reason: s);
      expect(por[s]!.dose, 0, reason: s);
    }
    // Mo foi lido pelo laboratório e está acima do NC.
    expect(por['Mo']!.analisado, isTrue);
    expect(por['Mo']!.valorAtual, 0.5);
    expect(por['Mo']!.deficiente, isFalse);
    // Foliar não depende de teor no solo.
    expect(por['Co']!.analisado, isFalse);
    expect(por['Co']!.dose, greaterThan(0));
    expect(por['Cu']!.deficiente, isTrue);
    expect(por['Cu']!.dose, greaterThan(0));
  });
}
