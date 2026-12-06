import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:soloforte/core/constants/app_routes.dart';
import 'package:soloforte/core/theme/app_colors.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';
import 'package:soloforte/features/analise/application/providers/analise_provider.dart';
import 'package:soloforte/features/clientes/application/providers/cliente_provider.dart';
import 'package:soloforte/features/clientes/domain/entities/fazenda_entity.dart';
import 'package:soloforte/features/clientes/domain/entities/talhao_entity.dart';
import 'package:soloforte/features/clientes/presentation/cliente_detail_tab.dart';
import 'package:soloforte/features/clientes/presentation/widgets/analise_vinculo_badge.dart';
import 'package:soloforte/features/clientes/presentation/widgets/cliente_detail_tab_views.dart';
import 'package:soloforte/features/historico/application/providers/historico_provider.dart';

class ClienteDetailScreen extends ConsumerStatefulWidget {
  const ClienteDetailScreen({
    super.key,
    required this.clienteId,
    this.initialTab = ClienteDetailTab.resumo,
  });

  final String clienteId;
  final ClienteDetailTab initialTab;

  @override
  ConsumerState<ClienteDetailScreen> createState() =>
      _ClienteDetailScreenState();
}

class _ClienteDetailScreenState extends ConsumerState<ClienteDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final Set<String> _expandedFazendas = <String>{};
  bool _syncingTabFromRoute = false;
  int? _pendingRouteTabIndex;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialTab.tabIndex,
    );
    _tabController.addListener(_syncRouteWithTabIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(clienteProvider.notifier)
          .carregarClienteDetalhe(widget.clienteId);
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_syncRouteWithTabIndex);
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ClienteDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab == widget.initialTab ||
        _tabController.index == widget.initialTab.tabIndex) {
      return;
    }

    // Aba já mudou em relação à rota anterior: toque humano vence o deep link.
    if (_tabController.index != oldWidget.initialTab.tabIndex) {
      _syncRouteWithTabIndex();
      return;
    }

    _pendingRouteTabIndex = widget.initialTab.tabIndex;
    _syncingTabFromRoute = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final pendingIndex = _pendingRouteTabIndex;
      _pendingRouteTabIndex = null;

      if (pendingIndex == null) {
        _syncingTabFromRoute = false;
        return;
      }

      if (_tabController.index != pendingIndex) {
        _tabController.index = pendingIndex;
      }
      _syncingTabFromRoute = false;
    });
  }

  String _displayName(String nome) {
    final normalized = nome.trim();
    return normalized.isEmpty ? 'Cliente sem nome' : normalized;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(clienteProvider);
    final cliente = state.clienteSelecionado;
    final analises = ref.watch(analisesPorClienteProvider(widget.clienteId));
    final pendentesCount = contarAnalisesComVinculoPendente(analises);
    final recomendacoesCount = ref
        .watch(recomendacoesPorClienteProvider(widget.clienteId))
        .maybeWhen(data: (items) => items.length, orElse: () => 0);

    return Scaffold(
      backgroundColor: context.appPalette.background,
      appBar: AppBar(
        title: Text(
          cliente == null ? 'Detalhe' : _displayName(cliente.nome),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        bottom: cliente == null
            ? null
            : PreferredSize(
                preferredSize:
                    const TabBar(tabs: [Tab(text: '')]).preferredSize,
                child: ClipRect(
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      const Tab(text: 'Resumo'),
                      const Tab(text: 'Propriedades'),
                      const Tab(text: 'Talhões'),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Análises'),
                            if (pendentesCount > 0) ...[
                              const SizedBox(width: 8),
                              _PendingTabBadge(count: pendentesCount),
                            ],
                          ],
                        ),
                      ),
                      const Tab(text: 'Recomendações'),
                    ],
                  ),
                ),
              ),
      ),
      body: Builder(
        builder: (context) {
          if (state.isLoading && cliente == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (cliente == null) {
            return const Center(child: Text('Cliente não encontrado.'));
          }

          return TabBarView(
            controller: _tabController,
            clipBehavior: Clip.hardEdge,
            children: [
              ClienteDetailResumoTab(
                key: ValueKey('cliente-tab-resumo-${cliente.id}'),
                cliente: cliente,
                totalAnalises: analises.length,
                totalRecomendacoes: recomendacoesCount,
                onCompartilharToken: () => Share.share(cliente.token),
                onCopiarToken: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await Clipboard.setData(ClipboardData(text: cliente.token));
                  if (!mounted) return;
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Token copiado!')),
                  );
                },
                onEditarCliente: () async {
                  final changed = await context.push<bool>(
                    AppRoutes.clienteEditarPath(cliente.id),
                  );
                  if (changed == true) {
                    await ref
                        .read(clienteProvider.notifier)
                        .carregarClienteDetalhe(cliente.id);
                  }
                },
              ),
              ClienteDetailPropriedadesTab(
                key: ValueKey('cliente-tab-propriedades-${cliente.id}'),
                cliente: cliente,
                expandedFazendas: _expandedFazendas,
                onToggleFazenda: (fazendaId) {
                  setState(() {
                    if (_expandedFazendas.contains(fazendaId)) {
                      _expandedFazendas.remove(fazendaId);
                    } else {
                      _expandedFazendas.add(fazendaId);
                    }
                  });
                },
                onAdicionarFazenda: _abrirNovaFazenda,
                onAdicionarTalhao: _abrirNovoTalhao,
                onTapTalhao: _abrirTalhaoEdicao,
                onDismissFazenda: (fazendaId) => _confirmarExclusao(
                  'Excluir propriedade?',
                  'Essa ação remove também os talhões cadastrados.',
                ).then((allowed) {
                  if (allowed == true) {
                    ref
                        .read(clienteProvider.notifier)
                        .deletarFazenda(cliente.id, fazendaId);
                  }
                  return allowed;
                }),
              ),
              ClienteDetailTalhoesTab(
                key: ValueKey('cliente-tab-talhoes-${cliente.id}'),
                cliente: cliente,
                onTapTalhao: _abrirTalhaoEdicao,
              ),
              ClienteDetailAnalisesTab(
                key: ValueKey('cliente-tab-analises-${cliente.id}'),
                clienteId: widget.clienteId,
                clienteNome: cliente.nome,
              ),
              ClienteDetailRecomendacoesTab(
                key: ValueKey('cliente-tab-recomendacoes-${cliente.id}'),
                clienteId: widget.clienteId,
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _abrirNovaFazenda() async {
    final changed = await context.push<bool>(
      AppRoutes.fazendaNovaPath(widget.clienteId),
    );
    if (changed == true) {
      await ref
          .read(clienteProvider.notifier)
          .carregarClienteDetalhe(widget.clienteId);
    }
  }

  void _syncRouteWithTabIndex() {
    if (!mounted || _syncingTabFromRoute || _tabController.indexIsChanging) {
      return;
    }

    final tab = ClienteDetailTab.values[_tabController.index];
    final targetPath = _tabRoutePath(tab);
    final currentLocation = GoRouterState.of(context).uri.toString();
    if (_tabLocationMatches(currentLocation, tab)) return;
    context.go(targetPath);
  }

  bool _tabLocationMatches(String location, ClienteDetailTab tab) {
    if (location == _tabRoutePath(tab)) return true;
    if (tab == ClienteDetailTab.analises &&
        location == AppRoutes.clienteAnalisesPath(widget.clienteId)) {
      return true;
    }
    return false;
  }

  String _tabRoutePath(ClienteDetailTab tab) {
    if (tab == ClienteDetailTab.resumo) {
      return AppRoutes.clienteDetalhePath(widget.clienteId);
    }
    return '${AppRoutes.clienteDetalhePath(widget.clienteId)}?'
        '${AppRoutes.clienteTabQuery}=${tab.name}';
  }

  Future<void> _abrirNovoTalhao(String fazendaId) async {
    final changed = await context.push<bool>(
      AppRoutes.talhaoNovoPath(widget.clienteId, fazendaId),
    );
    if (changed == true) {
      await ref
          .read(clienteProvider.notifier)
          .carregarClienteDetalhe(widget.clienteId);
    }
  }

  Future<void> _abrirTalhaoEdicao(
    FazendaEntity fazenda,
    TalhaoEntity talhao,
  ) async {
    final confirmed = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar talhão'),
              onTap: () => Navigator.of(context).pop('edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text(
                'Excluir talhão',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () => Navigator.of(context).pop('delete'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;

    if (confirmed == 'edit') {
      final changed = await context.push<bool>(
        AppRoutes.talhaoEditarPath(
          widget.clienteId,
          fazenda.id,
          talhao.id,
        ),
      );
      if (changed == true) {
        await ref
            .read(clienteProvider.notifier)
            .carregarClienteDetalhe(widget.clienteId);
      }
      return;
    }

    if (confirmed == 'delete') {
      final allowed = await _confirmarExclusao(
        'Excluir talhão?',
        'Esse registro será removido do cliente.',
      );
      if (!mounted) return;
      if (allowed == true) {
        await ref
            .read(clienteProvider.notifier)
            .deletarTalhao(widget.clienteId, fazenda.id, talhao.id);
      }
    }
  }

  Future<bool?> _confirmarExclusao(String title, String message) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Excluir',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingTabBadge extends StatelessWidget {
  const _PendingTabBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: AppColors.warning,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
