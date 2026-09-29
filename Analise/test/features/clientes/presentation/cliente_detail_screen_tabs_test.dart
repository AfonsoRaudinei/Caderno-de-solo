import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soloforte/core/constants/app_routes.dart';
import 'package:soloforte/domain/models/recomendacao_model.dart';
import 'package:soloforte/features/analise/application/providers/analise_provider.dart';
import 'package:soloforte/features/analise/domain/entities/analise_solo.dart';
import 'package:soloforte/features/clientes/application/providers/cliente_provider.dart';
import 'package:soloforte/features/clientes/data/datasources/cliente_firestore_datasource.dart';
import 'package:soloforte/features/clientes/data/repositories/cliente_repository.dart';
import 'package:soloforte/features/clientes/domain/entities/cliente_entity.dart';
import 'package:soloforte/features/clientes/domain/entities/fazenda_entity.dart';
import 'package:soloforte/features/clientes/presentation/cliente_detail_screen.dart';
import 'package:soloforte/features/clientes/presentation/cliente_detail_tab.dart';
import 'package:soloforte/features/analise/presentation/flows/importar_analise_pdf_flow.dart';
import 'package:soloforte/features/analise/presentation/flows/inserir_analise_manual_flow.dart';
import 'package:soloforte/features/historico/application/providers/historico_provider.dart';

class _FakeAnaliseNotifier extends AnaliseNotifier {
  @override
  Stream<List<AnaliseSolo>> build() async* {
    yield const [];
  }

  @override
  Future<void> repararVinculosLegados() async {}
}

class _FakeClienteNotifier extends ClienteNotifier {
  _FakeClienteNotifier(ClienteEntity cliente)
      : super(
          repository: _NoopClienteRepository(),
          waitForCurrentUserId:
              ({timeout = const Duration(seconds: 5)}) async => 'test-user',
          signOut: () async {},
        ) {
    state = ClienteState(clienteSelecionado: cliente, clientes: [cliente]);
  }
}

class _NoopClienteRepository extends ClienteRepository {
  _NoopClienteRepository() : super(_NoopDatasource());
}

class _NoopDatasource extends ClienteFirestoreDatasource {
  _NoopDatasource() : super(firestore: FakeFirebaseFirestore());
}

ClienteEntity _cliente({List<FazendaEntity> fazendas = const []}) {
  return ClienteEntity(
    id: 'c1',
    token: 'SF-2026-ABCD',
    nome: 'Cliente Teste',
    telefone: '',
    email: '',
    cidade: 'Palmas',
    estado: 'TO',
    fazendas: fazendas,
    usuarioId: 'user-1',
    criadoEm: DateTime(2026, 7, 14),
    atualizadoEm: DateTime(2026, 7, 14),
  );
}

GoRouter _buildRouter({
  required String initialLocation,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/clientes/:id',
        builder: (context, state) => ClienteDetailScreen(
          clienteId: state.pathParameters['id']!,
          initialTab: ClienteDetailTab.fromQuery(
            state.uri.queryParameters[AppRoutes.clienteTabQuery],
          ),
        ),
        routes: [
          GoRoute(
            path: 'analises',
            redirect: (context, state) {
              final clienteId = state.pathParameters['id']!;
              return '${AppRoutes.clienteDetalhePath(clienteId)}?'
                  '${AppRoutes.clienteTabQuery}=analises';
            },
          ),
        ],
      ),
    ],
  );
}

Widget _buildApp({
  required ClienteEntity cliente,
  required GoRouter router,
  List<AnaliseSolo> analises = const [],
}) {
  return ProviderScope(
    overrides: [
      clienteProvider.overrideWith((ref) => _FakeClienteNotifier(cliente)),
      analiseNotifierProvider.overrideWith(_FakeAnaliseNotifier.new),
      analisesPorClienteProvider.overrideWith((ref, id) => analises),
      recomendacoesPorClienteProvider.overrideWith(
        (ref, id) async => const <RecomendacaoModel>[],
      ),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

Future<void> _tapTab(WidgetTester tester, String label) async {
  final tabLabel = find.descendant(
    of: find.byType(TabBar),
    matching: find.text(label),
  );
  await tester.ensureVisible(tabLabel.first);
  await tester.tap(tabLabel.first);
  await tester.pump();
}

void _expectTabMarker(WidgetTester tester, String marker) {
  expect(find.textContaining(marker), findsOneWidget);
}

void main() {
  setUp(() {
    ImportarAnalisePdfFlow.executarOverride = null;
    InserirAnaliseManualFlow.executarOverride = null;
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.window.physicalSizeTestValue = const Size(1400, 900);
    binding.window.devicePixelRatioTestValue = 1.0;
  });

  tearDown(() {
    ImportarAnalisePdfFlow.executarOverride = null;
    InserirAnaliseManualFlow.executarOverride = null;
    TestWidgetsFlutterBinding.instance.window.clearPhysicalSizeTestValue();
    TestWidgetsFlutterBinding.instance.window.clearDevicePixelRatioTestValue();
  });

  testWidgets('TabBar fica contida em ClipRect', (tester) async {
    final router = _buildRouter(initialLocation: '/clientes/c1');
    await tester.pumpWidget(_buildApp(cliente: _cliente(), router: router));
    await tester.pumpAndSettle();

    expect(
      find.ancestor(
        of: find.byType(TabBar),
        matching: find.byType(ClipRect),
      ),
      findsOneWidget,
    );
  });

  testWidgets('troca rápida de abas mantém conteúdo sincronizado com a aba',
      (tester) async {
    final router = _buildRouter(initialLocation: '/clientes/c1');
    await tester.pumpWidget(_buildApp(cliente: _cliente(), router: router));
    await tester.pumpAndSettle();

    const sequence = <({String tab, String marker})>[
      (tab: 'Propriedades', marker: 'PROPRIEDADES'),
      (tab: 'Talhões', marker: 'Nenhum talhão cadastrado'),
      (tab: 'Análises', marker: 'Nenhuma análise vinculada'),
      (
        tab: 'Recomendações',
        marker: 'Nenhuma recomendação gerada para as análises deste cliente.',
      ),
      (tab: 'Talhões', marker: 'Nenhum talhão cadastrado'),
      (tab: 'Propriedades', marker: 'PROPRIEDADES'),
    ];

    for (final step in sequence) {
      await _tapTab(tester, step.tab);
      await tester.pump(const Duration(milliseconds: 166));
      await tester.pumpAndSettle();
      _expectTabMarker(tester, step.marker);
    }
  });

  testWidgets('toques consecutivos rápidos não deixam conteúdo de aba errada',
      (tester) async {
    final router = _buildRouter(initialLocation: '/clientes/c1');
    await tester.pumpWidget(_buildApp(cliente: _cliente(), router: router));
    await tester.pumpAndSettle();

    await _tapTab(tester, 'Análises');
    await tester.pump();
    await _tapTab(tester, 'Propriedades');
    await tester.pump();
    await _tapTab(tester, 'Análises');
    await tester.pump(const Duration(milliseconds: 166));
    await tester.pumpAndSettle();

    _expectTabMarker(tester, 'Nenhuma análise vinculada');
    expect(find.text('PROPRIEDADES'), findsNothing);
  });

  testWidgets('deep link legado /clientes/:id/analises abre aba Análises',
      (tester) async {
    final router = _buildRouter(
      initialLocation: AppRoutes.clienteAnalisesPath('c1'),
    );
    await tester.pumpWidget(_buildApp(cliente: _cliente(), router: router));
    await tester.pumpAndSettle();

    _expectTabMarker(tester, 'Nenhuma análise vinculada');
    expect(
      router.routeInformationProvider.value.uri.toString(),
      '/clientes/c1?tab=analises',
    );
  });

  testWidgets(
    'toque humano durante deep link legado respeita escolha do usuário',
    (tester) async {
      final router =
          _buildRouter(initialLocation: '/clientes/c1?tab=propriedades');
      await tester.pumpWidget(_buildApp(cliente: _cliente(), router: router));
      await tester.pumpAndSettle();

      _expectTabMarker(tester, 'PROPRIEDADES');

      await _tapTab(tester, 'Talhões');
      router.go(AppRoutes.clienteAnalisesPath('c1'));
      await tester.pump();
      await tester.pumpAndSettle();

      _expectTabMarker(tester, 'Nenhum talhão cadastrado');
      expect(find.textContaining('Nenhuma análise vinculada'), findsNothing);
      expect(
        router.routeInformationProvider.value.uri.toString(),
        '/clientes/c1?tab=talhoes',
      );
    },
  );

  testWidgets('estado vazio da aba Análises exibe botão + Adicionar Análise',
      (tester) async {
    final router = _buildRouter(initialLocation: '/clientes/c1?tab=analises');
    await tester.pumpWidget(_buildApp(cliente: _cliente(), router: router));
    await tester.pumpAndSettle();

    expect(find.text('+ Adicionar Análise'), findsOneWidget);
    _expectTabMarker(tester, 'Nenhuma análise vinculada');
  });

  testWidgets('aba Análises com itens mantém botão + Adicionar Análise',
      (tester) async {
    final analise = AnaliseSolo(
      id: 'a1',
      fazenda: 'Fazenda Teste',
      produtor: 'Cliente Teste',
      talhao: 'Talhão 01',
      numeroAmostra: 'A1',
      cultura: Cultura.soja,
      safra: '2025/26',
      laboratorio: 'Sellar',
      dataCadastro: DateTime(2026, 1, 1),
      profundidade: '0-20',
      clienteId: 'c1',
    );
    final router = _buildRouter(initialLocation: '/clientes/c1?tab=analises');
    await tester.pumpWidget(
      _buildApp(
        cliente: _cliente(),
        router: router,
        analises: [analise],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('+ Adicionar Análise'), findsOneWidget);
    expect(find.textContaining('Nenhuma análise vinculada'), findsNothing);
    expect(find.byIcon(Icons.science_outlined), findsOneWidget);
  });

  testWidgets('action sheet exibe Importar PDF e Inserção Manual',
      (tester) async {
    final router = _buildRouter(initialLocation: '/clientes/c1?tab=analises');
    await tester.pumpWidget(_buildApp(cliente: _cliente(), router: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Adicionar Análise'));
    await tester.pumpAndSettle();

    expect(find.text('Importar PDF'), findsOneWidget);
    expect(find.text('Inserção Manual'), findsOneWidget);
  });

  testWidgets('Importar PDF no action sheet dispara flow com clienteIdFixo',
      (tester) async {
    String? clienteIdFixoRecebido;
    ImportarAnalisePdfFlow.executarOverride =
        (context, ref, {popOnSuccess = false, clienteIdFixo}) async {
      clienteIdFixoRecebido = clienteIdFixo;
    };

    final router = _buildRouter(initialLocation: '/clientes/c1?tab=analises');
    await tester.pumpWidget(_buildApp(cliente: _cliente(), router: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Adicionar Análise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importar PDF'));
    await tester.pumpAndSettle();

    expect(clienteIdFixoRecebido, 'c1');
  });

  testWidgets('Inserção Manual no action sheet abre fluxo com clienteIdFixo',
      (tester) async {
    String? clienteIdFixoRecebido;
    String? clienteNomeRecebido;
    InserirAnaliseManualFlow.executarOverride =
        (context, ref, {clienteIdFixo, clienteNomeFixo}) async {
      clienteIdFixoRecebido = clienteIdFixo;
      clienteNomeRecebido = clienteNomeFixo;
    };

    final router = _buildRouter(initialLocation: '/clientes/c1?tab=analises');
    await tester.pumpWidget(_buildApp(cliente: _cliente(), router: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Adicionar Análise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inserção Manual'));
    await tester.pumpAndSettle();

    expect(clienteIdFixoRecebido, 'c1');
    expect(clienteNomeRecebido, 'Cliente Teste');
  });
}
