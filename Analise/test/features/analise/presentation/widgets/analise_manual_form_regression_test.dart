// ══════════════════════════════════════════════════════════
// GUARDIÃO — Inserção manual de análise (Cliente)
// Falha aqui = regressão visual ou de fluxo introduzida.
// NÃO alterar sem aprovação + atualizar casos abaixo.
// ══════════════════════════════════════════════════════════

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
import 'package:soloforte/features/analise/presentation/controllers/nova_analise_controller.dart';
import 'package:soloforte/features/analise/presentation/flows/vincular_hierarquia_salvar_flow.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_form_content.dart';
import 'package:soloforte/features/analise/presentation/widgets/cliente_travado_secao.dart';
import 'package:soloforte/features/clientes/application/providers/cliente_provider.dart';
import 'package:soloforte/features/clientes/data/datasources/cliente_firestore_datasource.dart';
import 'package:soloforte/features/clientes/data/repositories/cliente_repository.dart';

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
          repository: ClienteRepository(
            ClienteFirestoreDatasource(firestore: FakeFirebaseFirestore()),
          ),
          waitForCurrentUserId:
              ({timeout = const Duration(seconds: 5)}) async => 'user-1',
          signOut: () async {},
        );

  @override
  Future<void> carregarClientes() async {}
}

Future<void> _setLargeSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1400, 5200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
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
    ],
  );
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

void main() {
  setUp(() {
    VincularHierarquiaSalvarFlow.solicitarEVincularOverride = null;
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  tearDown(() {
    VincularHierarquiaSalvarFlow.solicitarEVincularOverride = null;
  });

  group('CONTRATO 1 — Títulos de seção em lista', () {
    testWidgets('seções principais permanecem visíveis', (tester) async {
      await _setLargeSurface(tester);
      final container = _makeContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(_buildForm(container: container));
      await tester.pumpAndSettle();

      container
          .read(novaAnaliseControllerProvider(null).notifier)
          .atualizarLaudoLaboratorio('Sellar');
      await tester.pumpAndSettle();

      expect(find.text('Amostra de solo'), findsOneWidget);
      for (final titulo in ['Localização', 'Composição Física']) {
        expect(find.text(titulo), findsOneWidget);
      }
      expect(find.text('IDENTIFICAÇÃO DO LAUDO'), findsNothing);
      expect(find.text('1. Identificação'), findsNothing);
    });
  });

  group('CONTRATO 2 — Layout lista sem grade multi-amostra', () {
    testWidgets('não exibe colunas A1/A2 nem botão de adicionar amostra',
        (tester) async {
      await _setLargeSurface(tester);
      final container = _makeContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(_buildForm(container: container));
      await tester.pumpAndSettle();

      expect(find.text('A1'), findsNothing);
      expect(find.text('A2'), findsNothing);
      expect(find.text('PARÂMETRO'), findsNothing);
      expect(find.byIcon(Icons.add), findsNothing);
      expect(find.text('Ir ao mapa'), findsOneWidget);
    });
  });

  group('CONTRATO 3 — Localização vazia não bloqueia save', () {
    testWidgets('salvar com GPS/latitude vazios conclui com sucesso',
        (tester) async {
      await _setLargeSurface(tester);
      final gateway = InMemoryBatchGateway();
      final container = _makeContainer(gateway: gateway);
      addTearDown(container.dispose);

      var saveSuccess = false;
      VincularHierarquiaSalvarFlow.solicitarEVincularOverride =
          (context, ref, {required analises, clienteIdFixo}) async {
        return analises
            .map((a) => a.copyWith(clienteId: 'c1'))
            .toList(growable: false);
      };

      await tester.pumpWidget(
        _buildForm(
          container: container,
          clienteIdFixo: 'c1',
          clienteNomeFixo: 'Cliente Teste',
          onSaveSuccess: () => saveSuccess = true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Localização'), findsOneWidget);
      expect(find.text('Selecionar ponto'), findsOneWidget);
      expect(find.byIcon(Icons.gps_not_fixed), findsNothing);

      await _preencherCabecalho(container, hierarquiaTravada: true);
      await _preencherAmostraMinima(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Salvar Análise'));
      await tester.pumpAndSettle();

      expect(saveSuccess, isTrue);
      expect(gateway.saveCalls, 1);
      expect(gateway.committed.first.latitude, isNull);
      expect(gateway.committed.first.longitude, isNull);
    });
  });

  group('CONTRATO 4 — Produtor travado vs editável', () {
    testWidgets('com clienteIdFixo exibe ClienteTravadoSecao com cadeado',
        (tester) async {
      await _setLargeSurface(tester);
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

      expect(find.byType(ClienteTravadoSecao), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.text('Cliente Teste'), findsWidgets);
      expect(
        find.descendant(
          of: find.byType(ClienteTravadoSecao),
          matching: find.byType(AppInput),
        ),
        findsNothing,
      );
    });

    testWidgets('sem clienteIdFixo mantém Produtor editável', (tester) async {
      await _setLargeSurface(tester);
      final container = _makeContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(_buildForm(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(ClienteTravadoSecao), findsNothing);
      expect(find.text('Produtor'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsNothing);
    });
  });
}
