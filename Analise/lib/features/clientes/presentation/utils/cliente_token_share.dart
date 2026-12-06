import 'package:share_plus/share_plus.dart';

/// Compartilha o token de acesso do cliente (mesmo fluxo do detalhe).
Future<void> compartilharClienteToken(String token) {
  return Share.share(token.trim());
}
