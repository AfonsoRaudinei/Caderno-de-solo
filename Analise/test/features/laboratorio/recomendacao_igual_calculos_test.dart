import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/domain/mappers/analise_mapper.dart';
import 'package:soloforte/domain/models/calibracao_profile.dart';
import 'package:soloforte/domain/usecases/calcular_recomendacao_completa_usecase.dart';
import 'package:soloforte/features/analise/domain/entities/analise_solo.dart';
import 'package:soloforte/features/config/application/services/calculos_referencia_service.dart';
import 'package:soloforte/features/config/domain/entities/tabela_metricas_defaults.dart';
import 'package:soloforte/features/laboratorio/presentation/recomendacao/widgets/avisos_section.dart';

/// Valores da amostra 1 do caso reportado, com Ca baixo para haver dose.
AnaliseSolo _amostra() => AnaliseSolo(
      id: 'a1',
      fazenda: 'Harmonia',
      produtor: 'Produtor',
      talhao: 'T1',
      numeroAmostra: '1',
      profundidade: '0-20',
      cultura: Cultura.soja,
      safra: '2025/26',
      laboratorio: 'Lab',
      dataCadastro: DateTime(2026, 1, 1),
      phCaCl2: 5.74,
      ca: 1.50,
      mg: 0.60,
      k: 0.17,
      al: 0,
      hMaisAl: 1.73,
      argila: 300,
      pRem: 20,
      pMehlich: 6,
      pResina: 8,
    );

CalibracaoProfile _calibracao() => CalibracaoProfile(
      id: 'c1',
      cliente: 'Produtor',
      fazenda: 'Harmonia',
      talhao: 'T1',
      safra: '2025/26',
      observacoes: '',
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
      nome: 'Albrecht + Y',
      cultura: 'Soja',
      parametrosCards: const <String, dynamic>{
        'corretivos': <String, dynamic>{
          'metodoCalagem': '⑥ Albrecht + Y',
          'calcario1': <String, dynamic>{'caO': 30, 'mgO': 16, 'prnt': 90},
          'calcario2': <String, dynamic>{'caO': 45, 'mgO': 3, 'prnt': 70},
          'usarSegundoCalcario': true,
          'proporcaoCalcario1': 50,
          'gesso': <String, dynamic>{'usarGesso': true},
        },
        'fosforo': <String, dynamic>{'referencia': 'IAC Bol.100'},
      },
    );

void main() {
  testWidgets('Identificação não estoura com média de várias amostras',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final base = const CalcularRecomendacaoCompletaUsecase()
        .execute(
          analise: AnaliseMapper.fromSolo(_amostra()),
          calibracao: _calibracao(),
          tabelas: TabelaMetricasDefaults.build()
              .map((tabela) => tabela.toJson())
              .toList(growable: false),
        )
        .recomendacao!;
    final resultado = base.copyWith(
      analise: base.analise.copyWith(
        id: List.filled(4, '20573.2024.V0.U-SBA24.12464').join('+'),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RecomendacaoIdentificacaoSection(
            resultado: resultado,
            produtor: 'Produtor',
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Produtor'), findsOneWidget);
  });

  test('Recomendação repete calagem, gesso e fósforo da tela Cálculos', () {
    final amostra = _amostra();
    final referencia = calcularReferencia([amostra], _calibracao());
    final tabelas = TabelaMetricasDefaults.build()
        .map((tabela) => tabela.toJson())
        .toList(growable: false);

    final resultado = const CalcularRecomendacaoCompletaUsecase()
        .execute(
          analise: AnaliseMapper.fromSolo(amostra),
          calibracao: _calibracao(),
          tabelas: tabelas,
          referencia: referencia,
        )
        .recomendacao!;
    final semReferencia = const CalcularRecomendacaoCompletaUsecase()
        .execute(
          analise: AnaliseMapper.fromSolo(amostra),
          calibracao: _calibracao(),
          tabelas: tabelas,
        )
        .recomendacao!;

    final calagem = referencia.calagem!;
    // Os dois motores divergem neste caso; a tela deve seguir o de Cálculos.
    expect(semReferencia.doseCalcarioTHa, isNot(calagem.doseFinalTHa));
    expect(calagem.doseFinalTHa, greaterThan(0));
    expect(resultado.doseCalcarioTHa, calagem.doseFinalTHa);
    expect(resultado.analise.vPercent, referencia.vPercent);
    expect(resultado.gesso.doseKgHa, referencia.gesso!.resultado.doseKgHa);
    expect(
      resultado.doseP2O5KgHa,
      referencia.fosforo!.doseTotalP2O5KgHa,
    );
    expect(resultado.ncFosforo, referencia.fosforo!.nc);
  });
}
