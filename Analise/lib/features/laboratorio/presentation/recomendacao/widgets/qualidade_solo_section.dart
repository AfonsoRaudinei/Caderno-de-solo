import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:soloforte/core/theme/app_colors.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';
import 'package:soloforte/core/widgets/app_card.dart';
import 'package:soloforte/domain/export/disponibilidade_nutrientes_calculator.dart';
import 'package:soloforte/domain/usecases/recomendacao_engine.dart';

/// Disponibilidade por pH no radar de `RECOMENDACAO.html`.
class RecomendacaoQualidadeSoloSection extends StatelessWidget {
  const RecomendacaoQualidadeSoloSection({super.key, required this.resultado});

  final ResultadoRecomendacao resultado;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final ph = PhEmAgua.de(
      agua: resultado.analise.phAgua,
      cacl2: resultado.analise.phCaCl2,
    );
    if (ph == null) {
      return AppCardSection(
        title: 'Qualidade do solo',
        child: Text(
          'pH em água ou CaCl2 não informado. Gráfico indisponível.',
          style: AppTextStyles.body.copyWith(color: AppColors.warning),
        ),
      );
    }
    final eixos = DisponibilidadeNutrientesCalculator.calcular(ph.valor);
    final phLabel = ph.valor.toStringAsFixed(1).replaceAll('.', ',');

    return AppCardSection(
      title: 'Qualidade do solo',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Disponibilidade de nutrientes',
            style: AppTextStyles.caption.copyWith(
              color: palette.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: AppTextStyles.body.copyWith(color: palette.textSecondary),
              children: [
                const TextSpan(text: 'pH do solo: '),
                TextSpan(
                  text: phLabel,
                  style: AppTextStyles.body.copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: '  (${ph.descricao})'),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Al é toxicidade. Quanto maior, pior.',
            style: AppTextStyles.caption.copyWith(color: AppColors.error),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 300,
            width: double.infinity,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              builder: (context, progresso, _) {
                return CustomPaint(
                  painter: _RadarPainter(
                    eixos: eixos,
                    grade: palette.border,
                    anel: palette.card,
                    apoio: palette.textSecondary,
                    progresso: progresso,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.eixos,
    required this.grade,
    required this.anel,
    required this.apoio,
    required this.progresso,
  });

  final List<DisponibilidadeEixo> eixos;
  final Color grade;
  final Color anel;
  final Color apoio;
  final double progresso;

  @override
  void paint(Canvas canvas, Size size) {
    if (eixos.isEmpty) return;
    final centro = Offset(size.width / 2, size.height / 2);
    final raio = math.min(size.width, size.height) * 0.30;
    final n = eixos.length;

    Offset ponto(int i, double fator) {
      final angulo = -math.pi / 2 + i * 2 * math.pi / n;
      return centro +
          Offset(
              math.cos(angulo) * raio * fator, math.sin(angulo) * raio * fator);
    }

    final gradePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = grade;
    for (final fator in const [0.25, 0.5, 0.75, 1.0]) {
      final path = Path()..moveTo(ponto(0, fator).dx, ponto(0, fator).dy);
      for (var i = 1; i < n; i++) {
        path.lineTo(ponto(i, fator).dx, ponto(i, fator).dy);
      }
      path.close();
      canvas.drawPath(path, gradePaint);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(centro, ponto(i, 1), gradePaint);
    }

    final area = Path()
      ..moveTo(
        ponto(0, eixos[0].value / 100 * progresso).dx,
        ponto(0, eixos[0].value / 100 * progresso).dy,
      );
    for (var i = 1; i < n; i++) {
      final p = ponto(i, eixos[i].value / 100 * progresso);
      area.lineTo(p.dx, p.dy);
    }
    area.close();
    canvas.drawPath(
      area,
      Paint()
        ..style = PaintingStyle.fill
        ..color = AppColors.primary.withValues(alpha: 0.12),
    );
    canvas.drawPath(
      area,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.primary,
    );

    for (var i = 0; i < n; i++) {
      final p = ponto(i, eixos[i].value / 100 * progresso);
      canvas.drawCircle(p, 5, Paint()..color = _cor(eixos[i].color));
      canvas.drawCircle(
        p,
        5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = anel,
      );
      _texto(canvas, eixos[i], ponto(i, 1.28), centro);
    }
  }

  void _texto(
    Canvas canvas,
    DisponibilidadeEixo eixo,
    Offset ancora,
    Offset centro,
  ) {
    final nome = TextPainter(
      text: TextSpan(
        text: '${eixo.label} ${eixo.value.toStringAsFixed(0)}',
        style: TextStyle(
          color: _cor(eixo.color),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 88);
    final sub = TextPainter(
      text: TextSpan(
        text: eixo.sublabel,
        style: TextStyle(color: apoio, fontSize: 9),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: 88);

    final dx = ancora.dx < centro.dx - 8
        ? ancora.dx - nome.width
        : (ancora.dx - centro.dx).abs() < 8
            ? ancora.dx - nome.width / 2
            : ancora.dx;
    nome.paint(canvas, Offset(dx, ancora.dy - 16));
    sub.paint(canvas, Offset(dx, ancora.dy - 2));
  }

  Color _cor(String hex) {
    final limpo = hex.replaceFirst('#', '');
    final valor = int.tryParse(limpo, radix: 16);
    if (valor == null) return apoio;
    return Color(0xFF000000 | valor);
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.progresso != progresso || oldDelegate.eixos != eixos;
  }
}
