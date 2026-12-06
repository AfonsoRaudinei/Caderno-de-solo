import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soloforte/features/analise/presentation/flows/importar_analise_pdf_flow.dart';
import 'package:soloforte/features/analise/presentation/flows/inserir_analise_manual_flow.dart';

/// Pontos de entrada para a feature Clientes acionar fluxos de análise sem
/// importar `presentation/` de outra feature.
abstract final class ClienteAnaliseEntradaActions {
  ClienteAnaliseEntradaActions._();

  static Future<void> importarPdf(
    BuildContext context,
    WidgetRef ref, {
    required String clienteId,
  }) {
    return ImportarAnalisePdfFlow.executar(
      context,
      ref,
      clienteIdFixo: clienteId,
    );
  }

  static Future<void> inserirManual(
    BuildContext context,
    WidgetRef ref, {
    required String clienteId,
    required String clienteNome,
  }) {
    return InserirAnaliseManualFlow.executar(
      context,
      ref,
      clienteIdFixo: clienteId,
      clienteNomeFixo: clienteNome,
    );
  }
}