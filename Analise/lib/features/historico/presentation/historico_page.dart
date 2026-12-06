import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soloforte/core/theme/app_colors.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/core/theme/app_theme.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';
import 'package:soloforte/core/widgets/app_card.dart';
import 'package:soloforte/core/widgets/app_visual_components.dart';
import 'package:soloforte/domain/models/recomendacao_model.dart';
import 'package:soloforte/features/historico/presentation/historico_card_widget.dart';
import 'package:soloforte/features/historico/presentation/historico_provider.dart';

class HistoricoPage extends ConsumerStatefulWidget {
  const HistoricoPage({super.key});

  @override
  ConsumerState<HistoricoPage> createState() => _HistoricoPageState();
}

class _HistoricoPageState extends ConsumerState<HistoricoPage> {
  String? _cultura;

  @override
  Widget build(BuildContext context) {
    final historicoAsync = ref.watch(historicoProvider);
    final palette = context.appPalette;
    final itens = historicoAsync.valueOrNull ?? const <RecomendacaoModel>[];
    final culturas = _culturasDe(itens);
    final culturaAtiva = culturas.contains(_cultura) ? _cultura : null;
    final visiveis = culturaAtiva == null
        ? itens
        : itens.where((item) => item.cultura == culturaAtiva).toList();

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text('Histórico'),
        actions: [
          if (itens.isNotEmpty)
            IconButton(
              key: const Key('historico_filtro'),
              tooltip: 'Filtrar por cultura',
              onPressed: () => _abrirFiltro(culturas, culturaAtiva),
              icon: Icon(
                Icons.tune,
                color: culturaAtiva == null ? null : palette.accent,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: historicoAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.lg),
              child: AppCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 36,
                    ),
                    const SizedBox(height: AppDimens.sm),
                    Text(
                      'Erro ao carregar histórico',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: AppDimens.xs),
                    Text(
                      '$err',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: AppDimens.sm),
                    TextButton(
                      onPressed: () => ref.invalidate(historicoProvider),
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          data: (_) {
            if (itens.isEmpty) {
              return const _EmptyState();
            }

            if (visiveis.isEmpty) {
              return _FiltroVazio(
                cultura: culturaAtiva ?? '',
                onLimpar: () => setState(() => _cultura = null),
              );
            }

            final grupos = _agruparPorMes(visiveis);
            final chaves = grupos.keys.toList(growable: false);

            return RefreshIndicator(
              onRefresh: () => ref.read(historicoProvider.notifier).refresh(),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.lg,
                  AppDimens.lg,
                  AppDimens.lg,
                  AppDimens.xl,
                ),
                itemCount: chaves.length,
                itemBuilder: (context, index) {
                  final chave = chaves[index];
                  final lista = grupos[chave] ?? const <RecomendacaoModel>[];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppDimens.sm,
                          top: AppDimens.xs,
                        ),
                        child: Row(
                          children: [
                            const AppIconFrame(
                              icon: Icons.history_rounded,
                              size: 32,
                              iconSize: 18,
                            ),
                            const SizedBox(width: AppDimens.sm),
                            Text(
                              chave.toUpperCase(),
                              style: AppTextStyles.sectionLabel.copyWith(
                                color: AppColors.textSecond,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...lista.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: AppDimens.md),
                          child: HistoricoCardWidget(recomendacao: item),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _abrirFiltro(List<String> culturas, String? atual) async {
    final escolha = await showModalBottomSheet<_FiltroEscolha>(
      context: context,
      backgroundColor: context.appPalette.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.radius2xl),
        ),
      ),
      builder: (context) {
        return _FiltroCulturaSheet(
          culturas: culturas,
          selecionada: atual,
        );
      },
    );
    if (!mounted || escolha == null) return;
    setState(() => _cultura = escolha.cultura);
  }

  List<String> _culturasDe(List<RecomendacaoModel> itens) {
    final culturas = itens.map((item) => item.cultura).toSet().toList();
    culturas.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return culturas;
  }

  Map<String, List<RecomendacaoModel>> _agruparPorMes(
    List<RecomendacaoModel> itens,
  ) {
    final grupos = <String, List<RecomendacaoModel>>{};

    for (final item in itens) {
      final data = item.createdAt ?? DateTime.now();
      final chave = '${_mesPtBr(data.month)} ${data.year}';
      grupos.putIfAbsent(chave, () => <RecomendacaoModel>[]).add(item);
    }

    return grupos;
  }

  String _mesPtBr(int mes) {
    const meses = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];

    if (mes < 1 || mes > 12) return 'Mês';
    return meses[mes - 1];
  }
}

class _FiltroEscolha {
  const _FiltroEscolha(this.cultura);

  final String? cultura;
}

class _FiltroCulturaSheet extends StatelessWidget {
  const _FiltroCulturaSheet({
    required this.culturas,
    required this.selecionada,
  });

  final List<String> culturas;
  final String? selecionada;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;

    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          const SizedBox(height: AppDimens.md),
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: palette.border,
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.lg,
              AppDimens.lg,
              AppDimens.lg,
              AppDimens.sm,
            ),
            child: Text(
              'Cultura',
              style: AppTextStyles.value.copyWith(color: palette.textPrimary),
            ),
          ),
          _OpcaoFiltro(
            titulo: 'Todas',
            selecionada: selecionada == null,
            onTap: () => Navigator.of(context).pop(const _FiltroEscolha(null)),
          ),
          for (final cultura in culturas)
            _OpcaoFiltro(
              titulo: cultura.isEmpty ? 'Cultura n/d' : cultura,
              selecionada: cultura == selecionada,
              onTap: () => Navigator.of(context).pop(_FiltroEscolha(cultura)),
            ),
          const SizedBox(height: AppDimens.sm),
        ],
      ),
    );
  }
}

class _OpcaoFiltro extends StatelessWidget {
  const _OpcaoFiltro({
    required this.titulo,
    required this.selecionada,
    required this.onTap,
  });

  final String titulo;
  final bool selecionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;

    return ListTile(
      title: Text(
        titulo,
        style: AppTextStyles.body.copyWith(
          color: palette.textPrimary,
          fontWeight: selecionada ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      trailing:
          selecionada ? Icon(Icons.check_rounded, color: palette.accent) : null,
      onTap: onTap,
    );
  }
}

class _FiltroVazio extends StatelessWidget {
  const _FiltroVazio({
    required this.cultura,
    required this.onLimpar,
  });

  final String cultura;
  final VoidCallback onLimpar;

  @override
  Widget build(BuildContext context) {
    final rotulo = cultura.isEmpty ? 'Cultura n/d' : cultura;

    return AppEmptyState(
      icon: Icons.filter_alt_off_outlined,
      title: 'Nada em $rotulo',
      message: 'Essa cultura não tem recomendação salva.',
      action: TextButton(
        onPressed: onLimpar,
        child: const Text('Ver todas'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppDimens.lg),
      child: Center(
        child: AppEmptyState(
          icon: Icons.history_rounded,
          title: 'Nenhuma recomendação salva ainda',
          message: 'Gere uma recomendação na aba Lab',
        ),
      ),
    );
  }
}
