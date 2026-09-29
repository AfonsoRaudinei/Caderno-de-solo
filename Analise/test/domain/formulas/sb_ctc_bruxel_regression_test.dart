import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/domain/entities/analise_completa.dart';
import 'package:soloforte/domain/formulas/calcario_formula.dart';
import 'package:soloforte/domain/formulas/types/calcario_input.dart';
import 'package:soloforte/domain/models/calibracao_profile.dart';
import 'package:soloforte/domain/services/recommendation_input_normalizer.dart';
import 'package:soloforte/domain/usecases/calcular_calagem_calculos_usecase.dart';
import 'package:soloforte/domain/value_objects/valor_nutriente.dart';
import 'package:soloforte/features/analise/domain/entities/analise_solo.dart';
import 'package:soloforte/features/analise/domain/usecases/calcular_derivados_analise.dart';
import 'package:soloforte/features/config/presentation/calculos/calculos_normalizador.dart';

/// Laudo Exata Brasil 20573.2024 — Eduardo José Bruxel de Sá, Talhão 1–4.
/// Referência: `analise_resultado_table.dart` (dataset de exemplo) e
/// `assets/lab_data/exata_brasil_20573_2024.json`.
///
/// SB = Ca + Mg + K (Na do laudo em mg/dm³ NÃO entra na soma).
/// CTC (T) = SB + H+Al; CTCe = SB + Al; V% = (SB / CTC) × 100.
const _duasCasas = 0.005;

class _AmostraBruxel {
  const _AmostraBruxel({
    required this.talhao,
    required this.ca,
    required this.mg,
    required this.k,
    required this.hMaisAl,
    required this.al,
    required this.naMgDm3,
    required this.sb,
    required this.ctc,
    required this.ctcEfetiva,
    required this.vPercent,
    required this.caPctT,
    required this.mgPctT,
    required this.kPctT,
    required this.hAlPctT,
  });

  final String talhao;
  final double ca;
  final double mg;
  final double k;
  final double hMaisAl;
  final double al;
  final double naMgDm3;
  final double sb;
  final double ctc;
  final double ctcEfetiva;
  final double vPercent;
  final double caPctT;
  final double mgPctT;
  final double kPctT;
  final double hAlPctT;
}

const _amostras = <_AmostraBruxel>[
  _AmostraBruxel(
    talhao: 'Talhão 1',
    ca: 2.94,
    mg: 1.21,
    k: 0.17,
    hMaisAl: 1.73,
    al: 0.0,
    naMgDm3: 3.07,
    sb: 4.32,
    ctc: 6.05,
    ctcEfetiva: 4.32,
    vPercent: 71.40,
    caPctT: 48.60,
    mgPctT: 20.00,
    kPctT: 2.81,
    hAlPctT: 28.60,
  ),
  _AmostraBruxel(
    talhao: 'Talhão 2',
    ca: 4.10,
    mg: 1.55,
    k: 0.15,
    hMaisAl: 1.42,
    al: 0.0,
    naMgDm3: 3.10,
    sb: 5.80,
    ctc: 7.22,
    ctcEfetiva: 5.80,
    vPercent: 80.33,
    caPctT: 56.79,
    mgPctT: 21.47,
    kPctT: 2.08,
    hAlPctT: 19.67,
  ),
  _AmostraBruxel(
    talhao: 'Talhão 3',
    ca: 3.78,
    mg: 1.62,
    k: 0.24,
    hMaisAl: 2.15,
    al: 0.0,
    naMgDm3: 2.80,
    sb: 5.64,
    ctc: 7.79,
    ctcEfetiva: 5.64,
    vPercent: 72.40,
    caPctT: 48.52,
    mgPctT: 20.80,
    kPctT: 3.08,
    hAlPctT: 27.60,
  ),
  _AmostraBruxel(
    talhao: 'Talhão 4',
    ca: 3.15,
    mg: 1.55,
    k: 0.20,
    hMaisAl: 2.39,
    al: 0.0,
    naMgDm3: 2.20,
    sb: 4.90,
    ctc: 7.29,
    ctcEfetiva: 4.90,
    vPercent: 67.22,
    caPctT: 43.21,
    mgPctT: 21.26,
    kPctT: 2.74,
    hAlPctT: 32.78,
  ),
];

void main() {
  const calc = CalcularDerivadosAnalise();
  const normalizer = RecommendationInputNormalizer();
  const calculosNormalizador = CalculosNormalizador();
  const calagemUsecase = CalcularCalagemCalculosUsecase();

  group('Eduardo Bruxel 20573.2024 — SB sem Na', () {
    for (final amostra in _amostras) {
      test('${amostra.talhao}: SB, CTC, CTCe e V% batem com 2 casas', () {
        final derivados = calc({
          'ca': amostra.ca,
          'mg': amostra.mg,
          'k': amostra.k,
          'al': amostra.al,
          'hMaisAl': amostra.hMaisAl,
          'na': amostra.naMgDm3,
        });

        expect(derivados['sb'], closeTo(amostra.sb, _duasCasas));
        expect(derivados['ctcTotal'], closeTo(amostra.ctc, _duasCasas));
        expect(
            derivados['ctcEfetiva'], closeTo(amostra.ctcEfetiva, _duasCasas));
        expect(derivados['vPct'], closeTo(amostra.vPercent, _duasCasas));
        expect(derivados['caPctT'], closeTo(amostra.caPctT, _duasCasas));
        expect(derivados['mgPctT'], closeTo(amostra.mgPctT, _duasCasas));
        expect(derivados['kPctT'], closeTo(amostra.kPctT, _duasCasas));
        expect(derivados['hAlPctT'], closeTo(amostra.hAlPctT, _duasCasas));
      });
    }

    test('Na em mg/dm³ não altera SB nem CTC (Talhão 1)', () {
      final comNa = calc({
        'ca': 2.94,
        'mg': 1.21,
        'k': 0.17,
        'al': 0.0,
        'hMaisAl': 1.73,
        'na': 3.07,
      });
      final semNa = calc({
        'ca': 2.94,
        'mg': 1.21,
        'k': 0.17,
        'al': 0.0,
        'hMaisAl': 1.73,
        'na': 0.0,
      });

      expect(comNa['sb'], closeTo(semNa['sb']!, 1e-12));
      expect(comNa['ctcTotal'], closeTo(semNa['ctcTotal']!, 1e-12));
      expect(comNa['ctcEfetiva'], closeTo(semNa['ctcEfetiva']!, 1e-12));
      expect(comNa['vPct'], closeTo(semNa['vPct']!, 1e-12));
    });
  });

  group('RecommendationInputNormalizer — SB sem Na', () {
    test('Talhão 1 deriva SB/CTC/V% ignorando Na do laudo', () {
      final input = normalizer.normalize(
        analise: AnaliseCompleta(
          id: 'bruxel-1',
          fazenda: 'SERROTE',
          produtor: 'EDUARDO JOSE BRUXEL DE SA',
          talhao: 'TALHÃO 1',
          cultura: 'Soja',
          laboratorio: 'Exata Brasil',
          dataCadastro: DateTime(2024, 9, 20),
          phAgua: const ValorNutriente(valor: null, analisado: false),
          phSmp: const ValorNutriente(valor: null, analisado: false),
          phCaCl2: const ValorNutriente(valor: 5.74, analisado: true),
          materiaOrganica: const ValorNutriente(valor: 2.078, analisado: true),
          argila: const ValorNutriente(valor: 41.9, analisado: true),
          pMehlich: const ValorNutriente(valor: 5.68, analisado: true),
          pResina: const ValorNutriente(valor: null, analisado: false),
          pRem: const ValorNutriente(valor: 29.19, analisado: true),
          k: const ValorNutriente(valor: 0.17, analisado: true),
          ca: const ValorNutriente(valor: 2.94, analisado: true),
          mg: const ValorNutriente(valor: 1.21, analisado: true),
          al: const ValorNutriente(valor: 0.0, analisado: true),
          hAl: const ValorNutriente(valor: 1.73, analisado: true),
          na: const ValorNutriente(valor: 3.07, analisado: true),
          s020: const ValorNutriente(valor: 3.40, analisado: true),
          s2040: const ValorNutriente(valor: null, analisado: false),
          b: const ValorNutriente(valor: 0.34, analisado: true),
          cu: const ValorNutriente(valor: 1.99, analisado: true),
          fe: const ValorNutriente(valor: 46.37, analisado: true),
          mn: const ValorNutriente(valor: 48.01, analisado: true),
          zn: const ValorNutriente(valor: 5.25, analisado: true),
          ni: const ValorNutriente(valor: null, analisado: false),
          mo: const ValorNutriente(valor: null, analisado: false),
          se: const ValorNutriente(valor: null, analisado: false),
          co: const ValorNutriente(valor: null, analisado: false),
        ),
      );

      expect(input.entity.sb, closeTo(4.32, _duasCasas));
      expect(input.entity.ctc, closeTo(6.05, _duasCasas));
      expect(input.entity.vPercent, closeTo(71.40, _duasCasas));
    });
  });

  group('CalculosNormalizador — SB sem Na quando o laudo não traz SB', () {
    test('Talhão 1 deriva SB/CTC/CTCe/V% a partir de Ca+Mg+K', () {
      final normalizada = calculosNormalizador.normalizar(
        AnaliseSolo(
          id: 'bruxel-1',
          fazenda: 'SERROTE',
          produtor: 'EDUARDO JOSE BRUXEL DE SA',
          talhao: 'TALHÃO 1',
          numeroAmostra: 'SBA24.124624',
          cultura: Cultura.soja,
          safra: '2024/25',
          laboratorio: 'Exata Brasil',
          dataCadastro: DateTime(2024, 9, 20),
          profundidade: '0-20',
          ca: 2.94,
          mg: 1.21,
          k: 0.17,
          al: 0.0,
          hMaisAl: 1.73,
          na: 3.07,
          argila: 419.0,
        ),
        label: 'Talhão 1',
        index: 1,
      );

      expect(normalizada.sb, closeTo(4.32, _duasCasas));
      expect(normalizada.ctc, closeTo(6.05, _duasCasas));
      expect(normalizada.ctcEfetiva, closeTo(4.32, _duasCasas));
      expect(normalizada.vPercent, closeTo(71.40, _duasCasas));
      expect(normalizada.na, closeTo(3.07, _duasCasas));
    });
  });

  group('Cálculo de Calagem — CTC/V% corrigidos', () {
    test('Talhão 4 (V% < 70) usa CTC 7.29, não a CTC inflada pelo Na', () {
      const amostra = _AmostraBruxel(
        talhao: 'Talhão 4',
        ca: 3.15,
        mg: 1.55,
        k: 0.20,
        hMaisAl: 2.39,
        al: 0.0,
        naMgDm3: 2.20,
        sb: 4.90,
        ctc: 7.29,
        ctcEfetiva: 4.90,
        vPercent: 67.22,
        caPctT: 43.21,
        mgPctT: 21.26,
        kPctT: 2.74,
        hAlPctT: 32.78,
      );

      final derivados = calc({
        'ca': amostra.ca,
        'mg': amostra.mg,
        'k': amostra.k,
        'al': amostra.al,
        'hMaisAl': amostra.hMaisAl,
        'na': amostra.naMgDm3,
      });

      final resultado = calagemUsecase(
        analise: CalculoCalagemAnaliseInput(
          id: 'bruxel-4',
          label: 'Talhão 4',
          talhao: 'TALHÃO 4',
          laboratorio: 'Exata Brasil',
          ca: amostra.ca,
          mg: amostra.mg,
          k: amostra.k,
          hAl: amostra.hMaisAl,
          al: amostra.al,
          ctc: derivados['ctcTotal'],
          vPercent: derivados['vPct'],
          materiaOrganica: 1.823,
          argila: 52.35,
          pRem: 28.53,
        ),
        calibracao: CalibracaoProfile(
          id: 'cal-bruxel',
          nome: 'Calagem Bruxel',
          cultura: 'Soja',
          safra: '2024/25',
          cliente: '',
          fazenda: '',
          talhao: '',
          observacoes: '',
          parametrosCards: const {
            'corretivos': {
              'metodoCalagem': '① Saturação por Bases (V%)',
              'referencia': '01 — Calagem: Motor de Cálculo',
              'tipoCalcario': 'Dolomítico',
              'calcario1': {'caO': 30.0, 'mgO': 16.0, 'prnt': 81.0},
              'usarSegundoCalcario': false,
              'v2': 70.0,
              'metodoIncorporacao': 'Sem incorporação',
              'profundidadeManual': 20.0,
              'sc': 1.0,
            },
          },
          createdAt: DateTime(2026, 9, 12),
          updatedAt: DateTime(2026, 9, 12),
        ),
      );

      final doseEsperada = CalcarioFormula.metodoV(
        CalcarioInput(
          vd: 70.0,
          va: amostra.vPercent,
          ctcPh7: amostra.ctc,
          prnt: 81.0,
          profundidade: 20.0,
        ),
      ).ncToneladas;

      expect(resultado.vAtual, closeTo(amostra.vPercent, _duasCasas));
      expect(resultado.doseFinalTHa, closeTo(doseEsperada, _duasCasas));
      expect(resultado.doseFinalTHa, greaterThan(0));

      final ctcInflada = amostra.sb + amostra.naMgDm3 + amostra.hMaisAl;
      final vInflado = ((amostra.sb + amostra.naMgDm3) / ctcInflada) * 100.0;
      expect(vInflado, greaterThan(70.0));
      expect(resultado.vAtual, lessThan(70.0));
    });
  });
}
