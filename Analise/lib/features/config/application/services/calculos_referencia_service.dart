import 'package:soloforte/domain/models/calibracao_profile.dart';
import 'package:soloforte/domain/usecases/aplicar_calculos_referencia_usecase.dart';
import 'package:soloforte/domain/usecases/calcular_calagem_calculos_usecase.dart';
import 'package:soloforte/domain/usecases/calcular_fosforo_calculos_usecase.dart';
import 'package:soloforte/domain/usecases/calcular_gesso_calculos_usecase.dart';
import 'package:soloforte/features/analise/domain/entities/analise_solo.dart';
import 'package:soloforte/features/config/presentation/calculos/analise_normalizada.dart';
import 'package:soloforte/features/config/presentation/calculos/calculos_normalizador.dart';

/// Entrada única dos cálculos, usada pelas telas Cálculos e Recomendação.
CalculoCalagemAnaliseInput entradaDeCalculo(
  AnaliseNormalizada media,
  CalibracaoProfile calibracao,
) {
  final fosforo = calibracao.parametrosCards['fosforo'];
  final referenciaP =
      fosforo is Map ? fosforo['referencia']?.toString() ?? '' : '';
  return CalculoCalagemAnaliseInput(
    id: media.id,
    label: media.label,
    talhao: media.talhao,
    laboratorio: media.laboratorio,
    phCaCl2: media.phCaCl2,
    materiaOrganica: media.materiaOrganica,
    ca: media.ca,
    mg: media.mg,
    k: media.k,
    hAl: media.hAl,
    al: media.al,
    ctc: media.ctc,
    vPercent: media.vPercent,
    p: referenciaP == 'IAC Bol.100'
        ? media.pResina ?? media.pMehlich
        : media.pMehlich ?? media.pResina,
    argila: media.argila,
    pRem: media.pRem,
  );
}

/// Média e cálculos das amostras escolhidas, como a tela Cálculos mostra.
CalculosReferencia calcularReferencia(
  List<AnaliseSolo> analises,
  CalibracaoProfile calibracao,
) {
  const normalizador = CalculosNormalizador();
  final media = normalizador.calcularMedia([
    for (var i = 0; i < analises.length; i++)
      normalizador.normalizar(
        analises[i],
        label: 'Amostra ${i + 1}',
        index: i + 1,
      ),
  ]);
  final entrada = entradaDeCalculo(media, calibracao);

  // Campo ausente não derruba a recomendação: o módulo fica com o motor.
  T? tentar<T>(T Function() calculo) {
    try {
      return calculo();
    } on StateError {
      return null;
    }
  }

  return CalculosReferencia(
    sb: media.sb,
    ctc: media.ctc,
    vPercent: media.vPercent,
    calagem: tentar(
      () => const CalcularCalagemCalculosUsecase()(
        analise: entrada,
        calibracao: calibracao,
      ),
    ),
    gesso: tentar(
      () => const CalcularGessoCalculosUsecase()(
        analise: entrada,
        calibracao: calibracao,
      ),
    ),
    fosforo: tentar(
      () => const CalcularFosforoCalculosUsecase()(
        analise: entrada,
        calibracao: calibracao,
      ),
    ),
  );
}
