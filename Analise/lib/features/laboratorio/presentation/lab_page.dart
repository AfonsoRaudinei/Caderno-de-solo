import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:soloforte/core/constants/app_routes.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/core/theme/app_theme.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';

/// Tela principal do Laboratório.
///
/// Quatro destinos em cards separados. Cada card diz, em uma frase,
/// o que a pessoa vai conseguir fazer — o ícone conduz, o texto confirma.
class LabPage extends StatelessWidget {
  const LabPage({super.key});

  static const String _calibracaoIcon = 'assets/icons/calibracao.png';
  static const String _recomendacaoIcon = 'assets/icons/recomendacao.png';
  static const String _referenciasIcon = 'assets/icons/referencias.png';
  static const String _historicoIcon = 'assets/icons/historico.png';

  static const double _maxContentWidth = 520;

  static const List<_LabDestination> _destinations = [
    _LabDestination(
      id: 'calibracao',
      title: 'Calibração',
      line: 'Seu critério para ler o laudo.',
      assetPath: _calibracaoIcon,
      route: AppRoutes.labCalibracao,
    ),
    _LabDestination(
      id: 'recomendacao',
      title: 'Recomendação',
      line: 'Da análise à dose, no campo.',
      assetPath: _recomendacaoIcon,
      route: AppRoutes.labRecomendacao,
    ),
    _LabDestination(
      id: 'referencias',
      title: 'Referências',
      line: 'Tabelas que explicam o número.',
      assetPath: _referenciasIcon,
      route: AppRoutes.labReferencias,
    ),
    _LabDestination(
      id: 'historico',
      title: 'Histórico',
      line: 'O que você já recomendou.',
      assetPath: _historicoIcon,
      route: AppRoutes.labHistorico,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text('Laboratório'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.screenPadding,
              AppDimens.lg,
              AppDimens.screenPadding,
              AppDimens.section,
            ),
            children: [
              Text(
                'Escolha o próximo passo.',
                style: AppTextStyles.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimens.xxl),
              for (var i = 0; i < _destinations.length; i++) ...[
                if (i > 0) const SizedBox(height: AppDimens.lg),
                _LabPathCard(
                  destination: _destinations[i],
                  onTap: () => context.push(_destinations[i].route),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LabDestination {
  const _LabDestination({
    required this.id,
    required this.title,
    required this.line,
    required this.assetPath,
    required this.route,
  });

  final String id;
  final String title;
  final String line;
  final String assetPath;
  final String route;
}

/// Card de destino: ícone pronto da família visual, título e uma frase.
///
/// O toque encolhe levemente a superfície. O retorno é imediato, sem
/// animação decorativa.
class _LabPathCard extends StatefulWidget {
  const _LabPathCard({
    required this.destination,
    required this.onTap,
  });

  final _LabDestination destination;
  final VoidCallback onTap;

  @override
  State<_LabPathCard> createState() => _LabPathCardState();
}

class _LabPathCardState extends State<_LabPathCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final destination = widget.destination;
    final radius = BorderRadius.circular(AppDimens.radius2xl);

    return AnimatedScale(
      scale: _pressed ? 0.985 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: palette.shadow,
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: palette.card,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('lab_destino_${destination.id}'),
            onHighlightChanged: (pressed) {
              if (_pressed == pressed) return;
              setState(() => _pressed = pressed);
            },
            onTap: widget.onTap,
            splashColor: palette.accent.withValues(
              alpha: palette.isDark ? 0.22 : 0.07,
            ),
            highlightColor: palette.accent.withValues(
              alpha: palette.isDark ? 0.14 : 0.04,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.lg,
                vertical: AppDimens.cardPadding,
              ),
              child: Row(
                children: [
                  Image.asset(
                    destination.assetPath,
                    width: AppDimens.cardIconSize,
                    height: AppDimens.cardIconSize,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.circle_outlined,
                      color: palette.accent,
                      size: AppDimens.iconSize,
                    ),
                  ),
                  const SizedBox(width: AppDimens.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          destination.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.value.copyWith(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppDimens.xs),
                        Text(
                          destination.line,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body.copyWith(
                            color: palette.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: palette.textTertiary,
                    size: AppDimens.iconSize,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
