import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/features/analise/presentation/controllers/nova_analise_controller.dart';

import '../../../support/analise_test_harness.dart';
import '../../../support/analise_test_factories.dart';

void _fillMin(NovaAnaliseController notifier, {required String talhao}) {
  notifier.atualizarCampo('talhao', talhao);
  notifier.atualizarCampo('profundidade', '0-20');
  notifier.atualizarCampo('phCaCl2', '5.4');
  notifier.atualizarCampo('k', '0.31');
  notifier.atualizarCampo('ca', '3.1');
  notifier.atualizarCampo('mg', '1.2');
}

void _fillCabecalho(NovaAnaliseController notifier) {
  notifier.atualizarLaudoProdutor('Produtor');
  notifier.atualizarLaudoFazenda('Fazenda');
  notifier.atualizarLaudoLaboratorio('Sellar');
  notifier.atualizarLaudoSafra('2025/2026');
}

void main() {
  group('NovaAnaliseController fluxo completo (integração headless)', () {
    test('salva uma amostra manual por sessão', () async {
      final gateway = InMemoryBatchGateway();
      final container = makeAnaliseContainer(gateway: gateway);
      addTearDown(container.dispose);

      final notifier =
          container.read(novaAnaliseControllerProvider(null).notifier);
      _fillCabecalho(notifier);
      _fillMin(notifier, talhao: 'T-01');

      final ok = await notifier.salvar();
      expect(ok, isTrue);
      expect(gateway.committed, hasLength(1));
      expect(gateway.committed.first.talhao, 'T-01');
    });

    test('falha com compensação não deixa estado parcial visível', () async {
      final gateway = InMemoryBatchGateway()..failWithCompensation = true;
      final container = makeAnaliseContainer(gateway: gateway);
      addTearDown(container.dispose);

      final notifier =
          container.read(novaAnaliseControllerProvider(null).notifier);
      _fillCabecalho(notifier);
      _fillMin(notifier, talhao: 'T-01');

      final ok = await notifier.salvar();
      expect(ok, isFalse);
      expect(gateway.committed, isEmpty);
    });

    test('retry idempotente não duplica', () async {
      final gateway = InMemoryBatchGateway();
      final container = makeAnaliseContainer(gateway: gateway);
      addTearDown(container.dispose);

      final notifier =
          container.read(novaAnaliseControllerProvider(null).notifier);
      final existente =
          makeAnalise(id: 'idem-01', talhao: 'T-IDEM', numeroAmostra: 'A-IDEM');
      notifier.carregarDeAnaliseSolo([existente]);

      final ok1 = await notifier.salvar();
      final ok2 = await notifier.salvar();
      expect(ok1, isTrue);
      expect(ok2, isTrue);
      expect(gateway.committed, hasLength(1));
      expect(gateway.committed.first.id, 'idem-01');
    });
  });
}
