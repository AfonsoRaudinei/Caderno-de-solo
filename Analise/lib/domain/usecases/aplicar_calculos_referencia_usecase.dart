import 'package:soloforte/domain/usecases/calcular_calagem_calculos_usecase.dart';
import 'package:soloforte/domain/usecases/calcular_fosforo_calculos_usecase.dart';
import 'package:soloforte/domain/usecases/calcular_gesso_calculos_usecase.dart';
import 'package:soloforte/domain/usecases/recomendacao_engine.dart';

/// Números da tela Cálculos que a Recomendação precisa repetir.
class CalculosReferencia {
  const CalculosReferencia({
    this.sb,
    this.ctc,
    this.vPercent,
    this.calagem,
    this.gesso,
    this.fosforo,
  });

  final double? sb;
  final double? ctc;
  final double? vPercent;
  final CalculoCalagemResultado? calagem;
  final CalculoGessoResultado? gesso;
  final CalculoFosforoResultado? fosforo;
}

/// Substitui calagem, gesso e fósforo do motor pelos da tela Cálculos.
///
/// O que não pôde ser calculado lá (campo ausente) fica como o motor entregou.
class AplicarCalculosReferenciaUsecase {
  const AplicarCalculosReferenciaUsecase();

  ResultadoRecomendacao call(
    ResultadoRecomendacao base,
    CalculosReferencia referencia,
  ) {
    final analise = base.analise.copyWith(
      sb: referencia.sb ?? base.analise.sb,
      ctc: referencia.ctc ?? base.analise.ctc,
      vPercent: referencia.vPercent ?? base.analise.vPercent,
    );
    var resultado = base.copyWith(analise: analise);

    final calagem = referencia.calagem;
    if (calagem != null) {
      final dose = calagem.doseFinalTHa;
      // Mesmos fatores de aporte do RecomendacaoEngine (Vale & Vitti, 2015).
      final ca = analise.ca + (calagem.caO / 100) * dose * 0.714 * (10 / 2);
      final mg = analise.mg + (calagem.mgO / 100) * dose * 0.603 * (10 / 2.43);
      resultado = resultado.copyWith(
        metodoCalagem: calagem.metodo,
        doseCalcarioTHa: dose,
        caEsperado: ca,
        mgEsperado: mg,
        vEsperado:
            analise.ctc > 0 ? ((ca + mg + analise.k) / analise.ctc) * 100 : 0,
        parcelamento: RecomendacaoEngine.montarParcelamento(
          dose,
          base.calibracao,
        ),
      );
    }

    final gesso = referencia.gesso;
    if (gesso != null) {
      resultado = resultado.copyWith(gesso: gesso.resultado);
    }

    final fosforo = referencia.fosforo;
    if (fosforo != null) {
      resultado = resultado.copyWith(
        modoFosforo: fosforo.modo,
        ncFosforo: fosforo.nc,
        doseP2O5KgHa: fosforo.doseTotalP2O5KgHa,
        // A tela Cálculos não aplica piso de manutenção (Legacy P).
        legacyP: false,
        avisos: resultado.avisos
            .where((a) => a != RecomendacaoEngine.avisoPisoLegacyP)
            .toList(growable: false),
      );
    }

    return resultado.copyWith(
      argumentos: RecomendacaoEngine.montarArgumentos(
        metodoCalagem: resultado.metodoCalagem,
        vEsperado: resultado.vEsperado,
        modoFosforo: resultado.modoFosforo,
        ncFosforo: resultado.ncFosforo,
        criterioPotassio: resultado.criterioPotassio,
      ),
    );
  }
}
