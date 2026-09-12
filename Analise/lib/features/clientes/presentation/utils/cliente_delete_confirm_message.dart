import 'package:soloforte/features/clientes/domain/entities/cliente_entity.dart';

String _displayName(String nome) {
  final normalized = nome.trim();
  return normalized.isEmpty ? 'Cliente sem nome' : normalized;
}

int totalTalhoesCliente(ClienteEntity cliente) {
  return cliente.fazendas
      .fold<int>(0, (sum, fazenda) => sum + fazenda.talhoes.length);
}

/// Texto do diálogo de exclusão na lista (contagem real de fazendas/talhões).
String buildClienteDeleteConfirmMessage(ClienteEntity cliente) {
  final nome = _displayName(cliente.nome);
  if (cliente.fazendas.isEmpty) {
    return 'Excluir $nome? Esta ação não pode ser desfeita.';
  }

  final fazendas = cliente.fazendas.length;
  final talhoes = totalTalhoesCliente(cliente);
  return 'Excluir $nome? Isso também removerá $fazendas fazenda(s) e '
      '$talhoes talhão(ões) vinculados. Esta ação não pode ser desfeita.';
}
