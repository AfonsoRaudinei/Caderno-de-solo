/// Nomes das rotas do SoloForte — go_router
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String cadastro = '/cadastro';
  static const String recuperarSenha = '/recuperar-senha';
  static const String verificarEmail = '/verificar-email';
  static const String authBootstrap = '/auth-bootstrap';

  static const String home = '/'; // Raiz redireciona
  static const String clientes = '/clientes';
  static const String clienteNovo = '/clientes/novo';
  static const String clienteDetalhe = '/clientes/:id';
  static const String clienteEditar = '/clientes/:id/editar';
  static const String fazendaNova = '/clientes/:id/fazenda/nova';
  static const String talhaoNovo =
      '/clientes/:id/fazenda/:fazendaId/talhao/novo';
  static const String fazendaEditar = '/clientes/:id/fazenda/:fazendaId/editar';
  static const String talhaoEditar =
      '/clientes/:id/fazenda/:fazendaId/talhao/:talhaoId/editar';
  static const String clienteAnalises = '/clientes/:id/analises';
  static const String clienteTabQuery = 'tab';
  static const String analise = '/analise';
  @Deprecated('Rota legada removida; use importação PDF na lista de análises')
  static const String analiseForm = '/analise/nova';
  static const String analiseDetail =
      '/analise/detalhe'; // + /:id via go_router
  static const String lab = '/lab';
  static const String labCalibracao = '/lab/calibracao';
  static const String labCalibracaoEditar = '/lab/calibracao/editar';
  static const String labRecomendacao = '/lab/recomendacao';
  static const String labReferencias = '/lab/referencias';
  static const String labRefTecnicas = '/lab/referencias/tecnicas';
  static const String labRefDetalhes = '/lab/referencias/detalhes';
  static const String labRefNova = '/lab/referencias/nova';
  static const String labRefMetricas = '/lab/referencias/metricas';
  static const String labRefAbsorcaoNutrientes =
      '/lab/referencias/absorcao-nutrientes';
  static const String labHistorico = '/lab/historico';
  static const String mapa = '/mapa';
  static const String historico = '/historico';
  static const String culturas = '/culturas';
  static const String config = '/config';

  @Deprecated('Use AppRoutes.labRefTecnicas')
  static const String baseDados = '/config/base-dados';
  @Deprecated('Use AppRoutes.labRefTecnicas')
  static const String baseDadosLegacyAlias = '/home/config/base-dados';
  @Deprecated('Use AppRoutes.labRefNova')
  static const String baseDadosForm = '/config/base-dados/nova';
  @Deprecated('Use AppRoutes.labRefDetalhes')
  static const String baseDadosDetalhe = '/config/base-dados/detalhe';
  static const String perfil = '/config/perfil';
  static const String feedback = '/config/feedback';
  static const String configLabTemplates = '/config/lab-templates';
  static const String configLabTemplateEdit = '/config/lab-templates/editar';
  @Deprecated('Use AppRoutes.labRefMetricas')
  static const String tabelaMetricas = '/config/metricas';
  static const String calculos = '/config/calculos';

  static String clienteDetalhePath(String id) => '/clientes/$id';

  static String clienteEditarPath(String id) => '/clientes/$id/editar';

  static String fazendaNovaPath(String id) => '/clientes/$id/fazenda/nova';

  static String talhaoNovoPath(String id, String fazendaId) =>
      '/clientes/$id/fazenda/$fazendaId/talhao/novo';

  static String fazendaEditarPath(String clienteId, String fazendaId) =>
      '/clientes/$clienteId/fazenda/$fazendaId/editar';

  static String talhaoEditarPath(
    String clienteId,
    String fazendaId,
    String talhaoId,
  ) =>
      '/clientes/$clienteId/fazenda/$fazendaId/talhao/$talhaoId/editar';

  static String clienteAnalisesPath(String id) => '/clientes/$id/analises';

  /// URL canônica para navegação interna (abas do detalhe do cliente).
  /// Entrada externa legada `/clientes/:id/analises` continua válida via redirect.
  static String clienteDetalheComAbaPath(String id, {String tab = 'resumo'}) {
    final normalized = tab.trim().toLowerCase();
    if (normalized.isEmpty || normalized == 'resumo') {
      return clienteDetalhePath(id);
    }
    return '${clienteDetalhePath(id)}?$clienteTabQuery=$normalized';
  }
}
