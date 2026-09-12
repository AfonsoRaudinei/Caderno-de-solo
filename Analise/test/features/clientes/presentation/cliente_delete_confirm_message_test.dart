import 'package:flutter_test/flutter_test.dart';
import 'package:soloforte/features/clientes/domain/entities/cliente_entity.dart';
import 'package:soloforte/features/clientes/domain/entities/fazenda_entity.dart';
import 'package:soloforte/features/clientes/domain/entities/talhao_entity.dart';
import 'package:soloforte/features/clientes/presentation/utils/cliente_delete_confirm_message.dart';

void main() {
  group('buildClienteDeleteConfirmMessage', () {
    test('sem fazendas usa texto simplificado', () {
      final cliente = ClienteEntity(
        id: '1',
        token: 'SF-2026-ABCD',
        nome: 'Ana',
        telefone: '',
        email: '',
        cidade: '',
        estado: '',
        usuarioId: 'u1',
        criadoEm: _fixedDate,
        atualizadoEm: _fixedDate,
      );

      expect(
        buildClienteDeleteConfirmMessage(cliente),
        'Excluir Ana? Esta ação não pode ser desfeita.',
      );
    });

    test('com fazendas e talhões inclui contagem', () {
      final cliente = ClienteEntity(
        id: '1',
        token: 'SF-2026-ABCD',
        nome: 'Ana',
        telefone: '',
        email: '',
        cidade: '',
        estado: '',
        usuarioId: 'u1',
        criadoEm: _fixedDate,
        atualizadoEm: _fixedDate,
        fazendas: [
          FazendaEntity(
            id: 'f1',
            nome: 'Fazenda 1',
            areaTotal: 100,
            criadoEm: _fixedDate,
            talhoes: [
              TalhaoEntity(
                id: 't1',
                nome: 'Talhão 1',
                area: 10,
                criadoEm: _fixedDate,
              ),
              TalhaoEntity(
                id: 't2',
                nome: 'Talhão 2',
                area: 20,
                criadoEm: _fixedDate,
              ),
            ],
          ),
          FazendaEntity(
            id: 'f2',
            nome: 'Fazenda 2',
            areaTotal: 50,
            criadoEm: _fixedDate,
          ),
        ],
      );

      expect(
        buildClienteDeleteConfirmMessage(cliente),
        'Excluir Ana? Isso também removerá 2 fazenda(s) e 2 talhão(ões) '
        'vinculados. Esta ação não pode ser desfeita.',
      );
    });
  });
}

final _fixedDate = DateTime(2026, 7, 14);
