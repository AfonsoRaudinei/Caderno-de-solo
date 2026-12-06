import 'package:flutter/material.dart';
import 'package:soloforte/core/widgets/app_card.dart';
import 'package:soloforte/core/widgets/nutrient_ph_bar_chart.dart';
import 'package:soloforte/domain/usecases/recomendacao_engine.dart';

class RecomendacaoQualidadeSoloSection extends StatelessWidget {
  const RecomendacaoQualidadeSoloSection({super.key, required this.resultado});

  final ResultadoRecomendacao resultado;

  @override
  Widget build(BuildContext context) {
    return AppCardSection(
      title: 'QUALIDADE DO SOLO',
      child: NutrientPhBarChart(ph: resultado.analise.ph),
    );
  }
}
