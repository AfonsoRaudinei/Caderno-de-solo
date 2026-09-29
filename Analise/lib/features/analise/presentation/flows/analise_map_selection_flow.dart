import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:soloforte/core/constants/app_routes.dart';

/// Abre o mapa em modo seleção e retorna o ponto escolhido.
abstract final class AnaliseMapSelectionFlow {
  AnaliseMapSelectionFlow._();

  static Future<LatLng?> selecionarPonto(
    BuildContext context, {
    String? analiseId,
  }) async {
    final params = <String, String>{
      if (analiseId != null && analiseId.trim().isNotEmpty)
        'analiseId': analiseId.trim(),
      'selectionMode': 'true',
    };
    final query = Uri(queryParameters: params).query;
    return context.push<LatLng>('${AppRoutes.mapa}?$query');
  }
}
