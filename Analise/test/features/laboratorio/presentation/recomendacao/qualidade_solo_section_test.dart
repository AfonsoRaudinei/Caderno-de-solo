import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/domain/entities/analise_entity.dart';
import 'package:soloforte/domain/entities/resultado_gesso.dart';
import 'package:soloforte/domain/models/calibracao_profile.dart';
import 'package:soloforte/domain/usecases/recomendacao_engine.dart';
import 'package:soloforte/features/laboratorio/presentation/recomendacao/widgets/qualidade_solo_section.dart';

void main() {
  testWidgets('qualidade do solo mostra o radar do HTML, sem gráfico de barras',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RecomendacaoQualidadeSoloSection(resultado: _resultado()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Disponibilidade de nutrientes'), findsOneWidget);
    expect(find.textContaining('5,9'), findsOneWidget);
    expect(find.textContaining('Al é toxicidade'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });
}

ResultadoRecomendacao _resultado() {
  return ResultadoRecomendacao(
    analise: const AnaliseEntity(
      id: 'a1',
      nome: 'Produtor',
      consultor: 'Consultor',
      fazenda: 'Harmonia',
      talhao: 'T01',
      localizacao: 'Serrote',
      cultura: 'Soja',
      ph: 5.9,
      phAgua: 5.9,
      mo: 2,
      p: 5,
      k: 0.3,
      ca: 3.1,
      mg: 1.8,
      hAl: 3.4,
      al: 0.1,
      s: 0,
      b: 0,
      cu: 0.1,
      fe: 1,
      mn: 1,
      zn: 0.2,
      sb: 8.2,
      ctc: 11.6,
      vPercent: 71,
      argila: 30,
    ),
    calibracao: CalibracaoProfile(
      id: 'c1',
      nome: 'Albrecht + Y',
      cultura: 'Soja',
      safra: '2026/2027',
      cliente: 'Produtor',
      fazenda: 'Harmonia',
      talhao: 'T01',
      observacoes: '',
      parametrosCards: const {},
      createdAt: DateTime(2026, 7, 10),
      updatedAt: DateTime(2026, 7, 10),
    ),
    metodoCalagem: 'Saturação por bases (V%)',
    doseCalcarioTHa: 0,
    vEsperado: 45,
    caEsperado: 3.1,
    mgEsperado: 1.8,
    relacaoCaMg: 1.7,
    parcelamento: const [],
    gesso: const ResultadoGesso(
      metodo: MetodoGesso.argilaEmbrapa,
      indicado: false,
      doseKgHa: 0,
      doseTHa: 0,
      sFornecidoKgHa: 0,
      caFornecidoKgHa: 0,
      caAumentoCmolcDm3: 0,
      observacoes: [],
    ),
    modoFosforo: 'Manutenção',
    ncFosforo: 4,
    doseP2O5KgHa: 0,
    legacyP: false,
    criterioPotassio: 'Teor absoluto',
    ncPotassio: 0,
    doseK2OKgHa: 0,
    relacoesK: const RelacoesK(
      relKMg: 0.18,
      relKCa: 0.1,
      alertas: [],
      kNaCTC: 2.8,
    ),
    micros: const [],
    grupos: const [],
    avisos: const [],
    argumentos: '',
  );
}
