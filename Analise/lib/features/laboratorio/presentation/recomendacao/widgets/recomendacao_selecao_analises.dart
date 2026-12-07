import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/core/theme/app_theme.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';
import 'package:soloforte/core/widgets/app_dropdown.dart';
import 'package:soloforte/features/analise/application/providers/analise_provider.dart';
import 'package:soloforte/features/analise/domain/entities/analise_solo.dart';
import 'package:soloforte/features/clientes/application/providers/cliente_provider.dart';
import 'package:soloforte/features/clientes/domain/entities/cliente_entity.dart';

/// Normaliza profundidade para filtro (padrão do app: 0-20).
String normalizarProfundidadeRecomendacao(String? raw) {
  final value = (raw ?? '').trim();
  if (value.isEmpty) return '0-20';
  final compact = value.replaceAll(' ', '').replaceAll('–', '-');
  if (compact.startsWith('0-20') || compact == '0a20') return '0-20';
  if (compact.startsWith('20-40') || compact == '20a40') return '20-40';
  return compact;
}

bool profundidadeMatchesFiltro(
  String? profundidade, {
  required bool include020,
  required bool include2040,
}) {
  if (!include020 && !include2040) return false;
  final normalized = normalizarProfundidadeRecomendacao(profundidade);
  if (normalized == '0-20') return include020;
  if (normalized == '20-40') return include2040;
  // Outras profundidades: mostra se pelo menos um filtro estiver ativo.
  return include020 || include2040;
}

String chipLabelAnalise(AnaliseSolo analise) {
  final talhao = analise.talhao.trim().isEmpty ? '—' : analise.talhao.trim();
  final amostra =
      analise.numeroAmostra.trim().isEmpty ? '—' : analise.numeroAmostra.trim();
  final prof = normalizarProfundidadeRecomendacao(analise.profundidade);
  return '$talhao · $amostra · $prof';
}

/// Seleção compacta: cliente → filtro profundidade → chips inline + adicionar.
class RecomendacaoSelecaoAnalises extends ConsumerStatefulWidget {
  const RecomendacaoSelecaoAnalises({
    super.key,
    required this.selecionados,
    required this.onChanged,
    this.initialClienteId,
  });

  final List<String> selecionados;
  final ValueChanged<List<String>> onChanged;
  final String? initialClienteId;

  @override
  ConsumerState<RecomendacaoSelecaoAnalises> createState() =>
      _RecomendacaoSelecaoAnalisesState();
}

class _RecomendacaoSelecaoAnalisesState
    extends ConsumerState<RecomendacaoSelecaoAnalises> {
  String? _clienteId;
  bool _filtro020 = true;
  bool _filtro2040 = true;
  bool _initialClienteApplied = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialClienteApplied) return;
    _initialClienteApplied = true;
    final initial = widget.initialClienteId?.trim();
    if (initial != null && initial.isNotEmpty) {
      _clienteId = initial;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _selecionarClientePorId(initial);
      });
    }
  }

  void _selecionarClientePorId(String id) {
    final clientes = ref.read(clienteProvider).clientes;
    final match = clientes.where((c) => c.id == id).firstOrNull;
    if (match != null) {
      ref.read(clienteProvider.notifier).selecionarCliente(match);
    }
  }

  void _onClienteChanged(String? id) {
    setState(() => _clienteId = id);
    if (id == null || id.isEmpty) {
      ref.read(clienteProvider.notifier).selecionarCliente(null);
      widget.onChanged(const []);
      return;
    }
    _selecionarClientePorId(id);
    // Remove seleção que não pertence ao novo cliente.
    final doCliente = ref.read(analisesPorClienteProvider(id));
    final idsCliente = doCliente.map((a) => a.id).toSet();
    final mantidos =
        widget.selecionados.where(idsCliente.contains).toList(growable: false);
    if (mantidos.length != widget.selecionados.length) {
      widget.onChanged(mantidos);
    }
  }

  List<AnaliseSolo> _candidatas(List<AnaliseSolo> doCliente) {
    return doCliente
        .where(
          (a) => profundidadeMatchesFiltro(
            a.profundidade,
            include020: _filtro020,
            include2040: _filtro2040,
          ),
        )
        .toList(growable: false);
  }

  Future<void> _abrirSheetAdicionar(List<AnaliseSolo> candidatas) async {
    final todas = ref.read(analiseNotifierProvider).valueOrNull ?? const [];
    final palette = context.appPalette;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: palette.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.radius2xl),
        ),
      ),
      builder: (sheetContext) {
        // Seleção local: o sheet fica aberto e permite marcar várias análises.
        var atual = List<String>.from(widget.selecionados);
        return StatefulBuilder(
          builder: (context, setSheet) {
            final labAtivo = _laboratorioAtivoDe(atual, todas);

            void alternar(String id) {
              HapticFeedback.selectionClick();
              setSheet(() {
                atual = atual.contains(id)
                    ? (List<String>.from(atual)..remove(id))
                    : [...atual, id];
              });
              widget.onChanged(List<String>.from(atual));
            }

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: palette.borderStrong,
                          borderRadius:
                              BorderRadius.circular(AppDimens.radiusPill),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Escolha as análises',
                      style: AppTextStyles.headline.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labAtivo != null && labAtivo.isNotEmpty
                          ? 'Marque quantas quiser. Mesmo laboratório: $labAtivo.'
                          : 'Marque quantas quiser.',
                      style: AppTextStyles.body.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * 0.5,
                      ),
                      child: candidatas.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: Text(
                                'Nenhuma análise para os filtros atuais.',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              itemCount: candidatas.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final analise = candidatas[index];
                                final id = analise.id;
                                final marcado = atual.contains(id);
                                final lab = analise.laboratorio.trim();
                                final bloqueado = labAtivo != null &&
                                    labAtivo.isNotEmpty &&
                                    !marcado &&
                                    lab != labAtivo;
                                return _OpcaoAnalise(
                                  optionKey: Key('amostra_option_$id'),
                                  titulo: chipLabelAnalise(analise),
                                  profundidade:
                                      normalizarProfundidadeRecomendacao(
                                    analise.profundidade,
                                  ),
                                  marcado: marcado,
                                  bloqueado: bloqueado,
                                  onTap: bloqueado ? null : () => alternar(id),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 50,
                      child: FilledButton(
                        key: const Key('btn_concluir_selecao'),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.accent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            atual.isEmpty
                                ? 'Concluir'
                                : 'Concluir · ${atual.length} '
                                    '${atual.length == 1 ? 'selecionada' : 'selecionadas'}',
                            key: ValueKey<int>(atual.length),
                            style: AppTextStyles.button,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String? _laboratorioAtivoDe(List<String> ids, List<AnaliseSolo> todas) {
    if (ids.isEmpty) return null;
    final primeira = todas.where((a) => a.id == ids.first);
    if (primeira.isEmpty) return null;
    return primeira.first.laboratorio.trim();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final clienteState = ref.watch(clienteProvider);
    final clientes = clienteState.clientes;
    final clienteId = _clienteId;

    final doCliente = clienteId == null || clienteId.isEmpty
        ? const <AnaliseSolo>[]
        : ref.watch(analisesPorClienteProvider(clienteId));
    final candidatas = _candidatas(doCliente);

    final selecionadas = <AnaliseSolo>[];
    for (final id in widget.selecionados) {
      final match = doCliente.where((a) => a.id == id);
      if (match.isNotEmpty) {
        selecionadas.add(match.first);
      } else {
        final all = ref.watch(analiseNotifierProvider).valueOrNull ?? const [];
        final fallback = all.where((a) => a.id == id);
        if (fallback.isNotEmpty) selecionadas.add(fallback.first);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppDropdown<String>(
          key: const Key('dropdown_cliente_recomendacao'),
          label: 'Cliente',
          hint: clientes.isEmpty ? 'Nenhum cliente cadastrado' : 'Selecione',
          value: clienteId != null && clientes.any((c) => c.id == clienteId)
              ? clienteId
              : null,
          items: clientes
              .map(
                (c) => AppDropdownItem<String>(
                  value: c.id,
                  label: _clienteLabel(c),
                ),
              )
              .toList(growable: false),
          onChanged: clientes.isEmpty ? null : _onClienteChanged,
        ),
        const SizedBox(height: AppDimens.lg),
        Text(
          'Profundidade',
          style: AppTextStyles.label.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppDimens.sm),
        Row(
          children: [
            _DepthToggle(
              toggleKey: const Key('filtro_prof_0_20'),
              label: '0-20 cm',
              selected: _filtro020,
              onTap: () => setState(() => _filtro020 = !_filtro020),
            ),
            const SizedBox(width: AppDimens.sm),
            _DepthToggle(
              toggleKey: const Key('filtro_prof_20_40'),
              label: '20-40 cm',
              selected: _filtro2040,
              onTap: () => setState(() => _filtro2040 = !_filtro2040),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.lg),
        _SelecionadasSanfona(
          selecionadas: selecionadas,
          habilitaAdicionar: clienteId != null && clienteId.isNotEmpty,
          onAdicionar: () => _abrirSheetAdicionar(candidatas),
          onRemover: (id) {
            HapticFeedback.selectionClick();
            widget.onChanged(
              List<String>.from(widget.selecionados)..remove(id),
            );
          },
        ),
        if (clienteId == null || clienteId.isEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Selecione um cliente para listar as análises.',
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ] else if (doCliente.isEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Nenhuma análise vinculada a este cliente.',
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ] else if (candidatas.isEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Nenhuma análise nas profundidades filtradas.',
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ],
      ],
    );
  }

  String _clienteLabel(ClienteEntity cliente) {
    final nome = cliente.nome.trim();
    return nome.isEmpty ? 'Cliente sem nome' : nome;
  }
}

/// Pílula de profundidade: liga/desliga com transição suave de cor.
class _DepthToggle extends StatelessWidget {
  const _DepthToggle({
    required this.toggleKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key toggleKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    return GestureDetector(
      key: toggleKey,
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? palette.accent.withValues(alpha: 0.12)
              : palette.surfaceAlt,
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          border: Border.all(
            color: selected ? palette.accent : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.label.copyWith(
                color: selected ? palette.accent : palette.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sanfona das análises escolhidas: o cabeçalho resume, o corpo lista.
class _SelecionadasSanfona extends StatefulWidget {
  const _SelecionadasSanfona({
    required this.selecionadas,
    required this.habilitaAdicionar,
    required this.onAdicionar,
    required this.onRemover,
  });

  final List<AnaliseSolo> selecionadas;
  final bool habilitaAdicionar;
  final VoidCallback onAdicionar;
  final ValueChanged<String> onRemover;

  @override
  State<_SelecionadasSanfona> createState() => _SelecionadasSanfonaState();
}

class _SelecionadasSanfonaState extends State<_SelecionadasSanfona> {
  bool _aberta = true;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final total = widget.selecionadas.length;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(
          color: total > 0
              ? palette.accent.withValues(alpha: 0.28)
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: const Key('sanfona_amostras_header'),
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            onTap: total == 0
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    setState(() => _aberta = !_aberta);
                  },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Amostras selecionadas',
                          style: AppTextStyles.label.copyWith(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            total == 0
                                ? 'Nenhuma ainda. Toque em Adicionar.'
                                : total == 1
                                    ? '1 análise na média'
                                    : '$total análises entram na média',
                            key: ValueKey<int>(total),
                            style: AppTextStyles.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (total > 0)
                    AnimatedRotation(
                      turns: _aberta ? 0.25 : 0,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        CupertinoIcons.chevron_right,
                        size: 18,
                        color: palette.textTertiary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: (_aberta && total > 0)
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final analise in widget.selecionadas)
                          TweenAnimationBuilder<double>(
                            key: ValueKey('anim_${analise.id}'),
                            tween: Tween(begin: 0.85, end: 1),
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutBack,
                            builder: (context, scale, child) => Transform.scale(
                              scale: scale,
                              child: child,
                            ),
                            child: InputChip(
                              key: Key('chip_selecionada_${analise.id}'),
                              label: Text(chipLabelAnalise(analise)),
                              onDeleted: () => widget.onRemover(analise.id),
                              deleteIconColor: palette.textSecondary,
                              backgroundColor: palette.card,
                              side: BorderSide(
                                color: palette.accent.withValues(alpha: 0.25),
                              ),
                              labelStyle: AppTextStyles.caption.copyWith(
                                color: palette.accent,
                                fontWeight: FontWeight.w600,
                              ),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('btn_adicionar_amostra'),
                onPressed: widget.habilitaAdicionar ? widget.onAdicionar : null,
                style: TextButton.styleFrom(
                  foregroundColor: palette.accent,
                  textStyle: AppTextStyles.label.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('+ Adicionar'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Linha do sheet: marca/desmarca com feedback de cor e ícone.
class _OpcaoAnalise extends StatelessWidget {
  const _OpcaoAnalise({
    required this.optionKey,
    required this.titulo,
    required this.profundidade,
    required this.marcado,
    required this.bloqueado,
    required this.onTap,
  });

  final Key optionKey;
  final String titulo;
  final String profundidade;
  final bool marcado;
  final bool bloqueado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    return Opacity(
      opacity: bloqueado ? 0.4 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color:
              marcado ? palette.accent.withValues(alpha: 0.10) : palette.card,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(
            color: marcado ? palette.accent : palette.border,
            width: marcado ? 1.4 : 0.8,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: optionKey,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Icon(
                      marcado
                          ? CupertinoIcons.checkmark_circle_fill
                          : bloqueado
                              ? CupertinoIcons.minus_circle
                              : CupertinoIcons.circle,
                      key: ValueKey<bool>(marcado),
                      size: 24,
                      color: marcado ? palette.accent : palette.textTertiary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      titulo,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textPrimary,
                        fontWeight: marcado ? FontWeight.w600 : FontWeight.w400,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: palette.surfaceAlt,
                      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    ),
                    child: Text(
                      profundidade,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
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
