import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:soloforte/core/constants/app_routes.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/core/theme/app_theme.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';

/// Tela principal do Laboratório.
///
/// Um destino principal em destaque (Recomendação, a tarefa que mais
/// importa) e os demais numa lista agrupada, no estilo iOS. Sem ícones
/// decorativos: a hierarquia vem de tamanho, cor e espaço.
class LabPage extends StatelessWidget {
  const LabPage({super.key});

  static const double _maxContentWidth = 520;

  static const _LabDestination _principal = _LabDestination(
    id: 'recomendacao',
    title: 'Recomendação',
    line: 'Da análise à dose, no campo.',
    route: AppRoutes.labRecomendacao,
  );

  static const List<_LabDestination> _secundarios = [
    _LabDestination(
      id: 'calibracao',
      title: 'Calibração',
      line: 'Seu critério para ler o laudo.',
      route: AppRoutes.labCalibracao,
    ),
    _LabDestination(
      id: 'referencias',
      title: 'Referências',
      line: 'Tabelas que explicam o número.',
      route: AppRoutes.labReferencias,
    ),
    _LabDestination(
      id: 'historico',
      title: 'Histórico',
      line: 'O que você já recomendou.',
      route: AppRoutes.labHistorico,
    ),
  ];

  void _abrir(BuildContext context, _LabDestination destino) {
    HapticFeedback.selectionClick();
    context.push(destino.route);
  }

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
              const SizedBox(height: AppDimens.xl),
              _EntradaSuave(
                atraso: Duration.zero,
                child: _CardPrincipal(
                  destination: _principal,
                  onTap: () => _abrir(context, _principal),
                ),
              ),
              const SizedBox(height: AppDimens.xxl),
              _EntradaSuave(
                atraso: const Duration(milliseconds: 90),
                child: Padding(
                  padding: const EdgeInsets.only(left: AppDimens.sm),
                  child: Text(
                    'MAIS DO LABORATÓRIO',
                    style: AppTextStyles.body.copyWith(
                      color: palette.textTertiary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.sm),
              _EntradaSuave(
                atraso: const Duration(milliseconds: 160),
                child: _ListaAgrupada(
                  destinos: _secundarios,
                  onTap: (d) => _abrir(context, d),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Entrada suave: o bloco sobe 14 px e aparece, com atraso por posição.
class _EntradaSuave extends StatelessWidget {
  const _EntradaSuave({required this.atraso, required this.child});

  final Duration atraso;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final total = const Duration(milliseconds: 420) + atraso;
    final inicio = atraso.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(inicio, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _LabDestination {
  const _LabDestination({
    required this.id,
    required this.title,
    required this.line,
    required this.route,
  });

  final String id;
  final String title;
  final String line;
  final String route;
}

/// Card em destaque: gradiente no azul de ação, círculos suaves ao fundo
/// e um único convite claro para abrir.
class _CardPrincipal extends StatefulWidget {
  const _CardPrincipal({required this.destination, required this.onTap});

  final _LabDestination destination;
  final VoidCallback onTap;

  @override
  State<_CardPrincipal> createState() => _CardPrincipalState();
}

class _CardPrincipalState extends State<_CardPrincipal> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final destination = widget.destination;
    final radius = BorderRadius.circular(AppDimens.radius2xl);
    final base = palette.accent;
    final fundo = Color.lerp(base, const Color(0xFF000000), 0.28)!;
    const sobreAcento = Color(0xFFFFFFFF);

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: AppMotion.press,
      curve: Curves.easeOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [base, fundo],
          ),
          boxShadow: [
            BoxShadow(
              color: base.withValues(alpha: 0.32),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('lab_destino_${destination.id}'),
            onHighlightChanged: (pressed) {
              if (_pressed == pressed) return;
              setState(() => _pressed = pressed);
            },
            onTap: widget.onTap,
            splashColor: sobreAcento.withValues(alpha: 0.12),
            highlightColor: sobreAcento.withValues(alpha: 0.06),
            child: Stack(
              children: [
                const Positioned(
                  right: -36,
                  top: -44,
                  child: _Circulo(diametro: 150, alpha: 0.10),
                ),
                const Positioned(
                  right: 38,
                  bottom: -62,
                  child: _Circulo(diametro: 110, alpha: 0.07),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppDimens.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'COMECE POR AQUI',
                        style: AppTextStyles.body.copyWith(
                          color: sobreAcento.withValues(alpha: 0.78),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: AppDimens.md),
                      Text(
                        destination.title,
                        style: AppTextStyles.value.copyWith(
                          color: sobreAcento,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: AppDimens.xs),
                      Text(
                        destination.line,
                        style: AppTextStyles.body.copyWith(
                          color: sobreAcento.withValues(alpha: 0.88),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: AppDimens.xl),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.lg,
                          vertical: AppDimens.sm + 2,
                        ),
                        decoration: BoxDecoration(
                          color: sobreAcento,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Abrir',
                              style: AppTextStyles.body.copyWith(
                                color: base,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              CupertinoIcons.arrow_right,
                              size: 15,
                              color: base,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Circulo extends StatelessWidget {
  const _Circulo({required this.diametro, required this.alpha});

  final double diametro;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: diametro,
        height: diametro,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFFFFFFF).withValues(alpha: alpha),
        ),
      ),
    );
  }
}

/// Lista agrupada estilo iOS: um cartão, linhas separadas por fio fino.
class _ListaAgrupada extends StatelessWidget {
  const _ListaAgrupada({required this.destinos, required this.onTap});

  final List<_LabDestination> destinos;
  final ValueChanged<_LabDestination> onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final radius = BorderRadius.circular(AppDimens.radius2xl);

    return DecoratedBox(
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
        child: Column(
          children: [
            for (var i = 0; i < destinos.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 0.6,
                  indent: AppDimens.lg,
                  color: palette.border,
                ),
              _LinhaDestino(
                destination: destinos[i],
                onTap: () => onTap(destinos[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LinhaDestino extends StatelessWidget {
  const _LinhaDestino({required this.destination, required this.onTap});

  final _LabDestination destination;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;

    return InkWell(
      key: Key('lab_destino_${destination.id}'),
      onTap: onTap,
      splashColor: palette.accent.withValues(
        alpha: palette.isDark ? 0.22 : 0.07,
      ),
      highlightColor: palette.accent.withValues(
        alpha: palette.isDark ? 0.14 : 0.04,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.lg,
          vertical: AppDimens.lg,
        ),
        child: Row(
          children: [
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
              CupertinoIcons.chevron_right,
              color: palette.textTertiary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
