import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/core/widgets/app_input.dart';
import 'package:soloforte/data/repositories/auth_repository_impl.dart';
import 'package:soloforte/domain/repositories/auth_repository.dart';
import 'package:soloforte/features/analise/application/providers/analise_persistence_gateway.dart';
import 'package:soloforte/features/analise/application/providers/analise_provider.dart';
import 'package:soloforte/features/analise/application/providers/produtor_configurado_provider.dart';
import 'package:soloforte/features/analise/domain/entities/analise_solo.dart';
import 'package:soloforte/features/analise/presentation/flows/vincular_hierarquia_salvar_flow.dart';
import 'package:soloforte/features/analise/presentation/controllers/nova_analise_controller.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_form_content.dart';
import 'package:soloforte/features/analise/presentation/widgets/cliente_travado_secao.dart';
import 'package:soloforte/features/clientes/application/providers/cliente_provider.dart';
import 'package:soloforte/features/clientes/data/datasources/cliente_firestore_datasource.dart';
import 'package:soloforte/features/clientes/data/repositories/cliente_repository.dart';
import 'package:soloforte/features/clientes/domain/entities/cliente_entity.dart';
import 'package:soloforte/features/clientes/domain/entities/fazenda_entity.dart';
import 'package:soloforte/features/clientes/domain/entities/talhao_entity.dart';

import '../../../../support/analise_test_harness.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  String? currentUserId() => 'user-1';

  @override
  Future<String?> waitForCurrentUserId({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    return 'user-1';
  }

  @override
  Future<void> enviarEmailRedefinicaoSenha(String email) async {}

  @override
  Future<void> login({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> logout() async {}
}

class _FakeProdutorConfigurado extends ProdutorConfiguradoNotifier {
  @override
  Future<String?> build() async => null;
}

class _FakeAnaliseNotifier extends AnaliseNotifier {
  @override
  Stream<List<AnaliseSolo>> build() async* {
    yield const [];
  }

  @override
  Future<void> registrarVinculosPosSalvar(List<AnaliseSolo> analises) async {}

  @override
  Future<void> repararProdutoresLegados() async {}
}

class _FakeClienteNotifier extends ClienteNotifier {
  _FakeClienteNotifier()
      : super(
          repository: _FakeClienteRepository(),
          waitForCurrentUserId:
              ({timeout = const Duration(seconds: 5)}) async => 'user-1',
          signOut: () async {},
        );

  @override
  Future<void> carregarClientes() async {}
}

class _FakeClienteRepository extends ClienteRepository {
  _FakeClienteRepository()
      : super(ClienteFirestoreDatasource(firestore: FakeFirebaseFirestore()));

  @override
  Future<List<ClienteEntity>> listarClientes(String usuarioId) async {
    return [
      ClienteEntity(
        id: 'c1',
        token: 'tok',
        nome: 'Cliente Teste',
        telefone: '',
        email: '',
        cidade: 'Palmas',
        estado: 'TO',
        usuarioId: 'user-1',
        criadoEm: DateTime(2026, 1),
        atualizadoEm: DateTime(2026, 1),
        fazendas: [
          FazendaEntity(
            id: 'f1',
            nome: 'Fazenda Teste',
            areaTotal: 100,
            criadoEm: DateTime(2026, 1),
            talhoes: [
              TalhaoEntity(
                id: 't1',
                nome: 'Talhão 01',
                area: 10,
                criadoEm: DateTime(2026, 1),
              ),
            ],
          ),
        ],
      ),
    ];
  }
}

Future<void> _preencherCabecalho(
  ProviderContainer container, {
  required bool hierarquiaTravada,
}) async {
  final notifier = container.read(novaAnaliseControllerProvider(null).notifier);
  if (!hierarquiaTravada) {
    notifier.atualizarLaudoProdutor('Produtor Livre');
    notifier.atualizarLaudoFazenda('Fazenda Livre');
  } else {
    notifier.configurarContextoCliente(
      clienteIdFixo: 'c1',
      clienteNomeFixo: 'Cliente Teste',
    );
  }
  notifier.atualizarLaudoLaboratorio('Sellar');
  notifier.atualizarLaudoSafra('2025/2026');
}

Future<void> _editarCampoNoSheet(
  WidgetTester tester,
  String fieldKey,
  String value,
) async {
  await tester.ensureVisible(find.byKey(ValueKey('edit_row_$fieldKey')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey('edit_row_$fieldKey')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).last, value);
  await tester.tap(find.text('Salvar'));
  await tester.pumpAndSettle();
}

Future<void> _preencherAmostraMinima(WidgetTester tester) async {
  await _editarCampoNoSheet(tester, 'profundidade', '0-20');
  await _editarCampoNoSheet(tester, 'phCaCl2', '5.4');
  await _editarCampoNoSheet(tester, 'k', '0.31');
  await _editarCampoNoSheet(tester, 'ca', '3.1');
  await _editarCampoNoSheet(tester, 'mg', '1.2');
}

Widget _buildForm({
  required ProviderContainer container,
  String? clienteIdFixo,
  String? clienteNomeFixo,
  VoidCallback? onSaveSuccess,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      home: Scaffold(
        body: AnaliseFormContent(
          analiseInicial: null,
          clienteIdFixo: clienteIdFixo,
          clienteNomeFixo: clienteNomeFixo,
          onSaveSuccess: onSaveSuccess ?? () {},
        ),
      ),
    ),
  );
}

ProviderContainer _makeContainer({InMemoryBatchGateway? gateway}) {
  return ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      analisePersistenceGatewayProvider.overrideWithValue(
        gateway ?? InMemoryBatchGateway(),
      ),
      produtorConfiguradoProvider.overrideWith(_FakeProdutorConfigurado.new),
      analiseNotifierProvider.overrideWith(_FakeAnaliseNotifier.new),
      clienteProvider.overrideWith((ref) => _FakeClienteNotifier()),
      clienteRepositoryProvider.overrideWithValue(_FakeClienteRepository()),
    ],
  );
}

void main() {
  setUp(() {
    VincularHierarquiaSalvarFlow.solicitarEVincularOverride = null;
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.window.physicalSizeTestValue = const Size(1400, 900);
    binding.window.devicePixelRatioTestValue = 1.0;
  });

  tearDown(() {
    VincularHierarquiaSalvarFlow.solicitarEVincularOverride = null;
    TestWidgetsFlutterBinding.instance.window.clearPhysicalSizeTestValue();
    TestWidgetsFlutterBinding.instance.window.clearDevicePixelRatioTestValue();
  });

  testWidgets('salvar com sucesso persiste análise via gateway',
      (tester) async {
    final gateway = InMemoryBatchGateway();
    final container = _makeContainer(gateway: gateway);
    addTearDown(container.dispose);

    var saveSuccess = false;
    VincularHierarquiaSalvarFlow.solicitarEVincularOverride =
        (context, ref, {required analises, clienteIdFixo}) async {
      return analises
          .map(
            (analise) => analise.copyWith(
              clienteId: 'cliente-livre',
              fazendaId: 'f1',
              talhaoId: 't1',
            ),
          )
          .toList(growable: false);
    };

    await tester.pumpWidget(
      _buildForm(
        container: container,
        onSaveSuccess: () => saveSuccess = true,
      ),
    );
    await tester.pumpAndSettle();

    await _preencherCabecalho(container, hierarquiaTravada: false);
    await _preencherAmostraMinima(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar Análise'));
    await tester.pumpAndSettle();

    expect(saveSuccess, isTrue);
    expect(gateway.saveCalls, 1);
    expect(gateway.committed, hasLength(1));
    expect(gateway.committed.first.clienteId, 'cliente-livre');
    expect(gateway.committed.first.sb, isNotNull);
    expect(gateway.committed.first.ctc, isNotNull);
  });

  testWidgets('clienteIdFixo repassa fixo ao fluxo de hierarquia',
      (tester) async {
    final gateway = InMemoryBatchGateway();
    final container = _makeContainer(gateway: gateway);
    addTearDown(container.dispose);

    String? clienteIdFixoRecebido;
    VincularHierarquiaSalvarFlow.solicitarEVincularOverride =
        (context, ref, {required analises, clienteIdFixo}) async {
      clienteIdFixoRecebido = clienteIdFixo;
      return analises
          .map((analise) => analise.copyWith(clienteId: 'c1'))
          .toList(growable: false);
    };

    await tester.pumpWidget(
      _buildForm(
        container: container,
        clienteIdFixo: 'c1',
        clienteNomeFixo: 'Cliente Teste',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cliente Teste'), findsWidgets);

    await _preencherCabecalho(container, hierarquiaTravada: true);
    await _preencherAmostraMinima(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar Análise'));
    await tester.pumpAndSettle();

    expect(clienteIdFixoRecebido, 'c1');
    expect(gateway.committed.first.clienteId, 'c1');
  });

  testWidgets('clienteIdFixo exibe Produtor travado no header do formulário',
      (tester) async {
    final container = _makeContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _buildForm(
        container: container,
        clienteIdFixo: 'c1',
        clienteNomeFixo: 'Cliente Teste',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cliente Teste'), findsWidgets);
    expect(find.byType(ClienteTravadoSecao), findsOneWidget);
    expect(find.text('Produtor'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('clienteIdFixo abre sheet de hierarquia com cliente travado',
      (tester) async {
    final gateway = InMemoryBatchGateway();
    final container = _makeContainer(gateway: gateway);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _buildForm(
        container: container,
        clienteIdFixo: 'c1',
        clienteNomeFixo: 'Cliente Teste',
      ),
    );
    await tester.pumpAndSettle();

    await _preencherCabecalho(container, hierarquiaTravada: true);
    await _preencherAmostraMinima(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar Análise'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.lock_outline), findsWidgets);
    expect(find.text('Cliente Teste'), findsWidgets);
  });
}
