import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soloforte/domain/services/location_service.dart';
import 'package:soloforte/features/analise/application/observability/analise_telemetry.dart';
import 'package:soloforte/features/analise/application/providers/analise_telemetry_provider.dart';
import 'package:soloforte/features/analise/domain/entities/analise_solo.dart';
import 'package:soloforte/features/analise/domain/models/analise_draft.dart';
import 'package:soloforte/features/analise/application/providers/analise_persistence_gateway.dart';
import 'package:soloforte/features/analise/domain/persistence/save_batch.dart';
import 'package:soloforte/features/analise/domain/usecases/calcular_derivados_analise.dart';
import 'package:soloforte/features/analise/domain/validation/analise_data_contract.dart';
import 'package:soloforte/features/analise/presentation/formatters/coordinate_formatter.dart';
import 'package:uuid/uuid.dart';

/// Estado do controller da tabela de nova análise
class NovaAnaliseState {
  final List<AnaliseDraft> analises;
  final bool isSaving;
  final String? error;
  final ValidationSnapshot validation;
  final String? highlightedCellKey;
  final int issueCursor;

  // Campos globais de nível de laudo (Zona 1)
  final String laudoProdutor;
  final String laudoFazenda;
  final String laudoLaboratorio;
  final String laudoSafra;
  final String? clienteIdFixo;

  const NovaAnaliseState({
    required this.analises,
    this.isSaving = false,
    this.error,
    this.validation = ValidationSnapshot.empty,
    this.highlightedCellKey,
    this.issueCursor = 0,
    this.laudoProdutor = '',
    this.laudoFazenda = '',
    this.laudoLaboratorio = '',
    this.laudoSafra = '',
    this.clienteIdFixo,
  });

  NovaAnaliseState copyWith({
    List<AnaliseDraft>? analises,
    bool? isSaving,
    String? error,
    bool clearError = false,
    ValidationSnapshot? validation,
    String? highlightedCellKey,
    bool clearHighlightedCell = false,
    int? issueCursor,
    String? laudoProdutor,
    String? laudoFazenda,
    String? laudoLaboratorio,
    String? laudoSafra,
    String? clienteIdFixo,
    bool clearClienteIdFixo = false,
  }) {
    return NovaAnaliseState(
      analises: analises ?? this.analises,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      validation: validation ?? this.validation,
      highlightedCellKey: clearHighlightedCell
          ? null
          : (highlightedCellKey ?? this.highlightedCellKey),
      issueCursor: issueCursor ?? this.issueCursor,
      laudoProdutor: laudoProdutor ?? this.laudoProdutor,
      laudoFazenda: laudoFazenda ?? this.laudoFazenda,
      laudoLaboratorio: laudoLaboratorio ?? this.laudoLaboratorio,
      laudoSafra: laudoSafra ?? this.laudoSafra,
      clienteIdFixo:
          clearClienteIdFixo ? null : (clienteIdFixo ?? this.clienteIdFixo),
    );
  }
}

/// Controller da tabela planilha (uso interno/testes; sem rota de tela).
class NovaAnaliseController extends StateNotifier<NovaAnaliseState> {
  final Ref _ref;
  final _calc = const CalcularDerivadosAnalise();
  final _validator = const AnaliseValidationEngine();
  final _uuid = const Uuid();
  final LocationService _locationService = LocationServiceImpl();

  /// Máximo de colunas (amostras) permitido
  static const int maxColunas = 6;

  NovaAnaliseController(this._ref, {AnaliseSolo? analiseParaEditar})
      : super(
          NovaAnaliseState(
            analises: analiseParaEditar != null
                ? [AnaliseDraft.fromAnaliseSolo(analiseParaEditar)]
                : [AnaliseDraft.empty()],
            laudoProdutor: analiseParaEditar?.produtor ?? '',
            laudoFazenda: analiseParaEditar?.fazenda ?? '',
            laudoLaboratorio: analiseParaEditar?.laboratorio ?? '',
            laudoSafra: analiseParaEditar?.safra ?? '',
          ),
        ) {
    _refreshValidation();
  }

  void configurarContextoCliente({
    String? clienteIdFixo,
    String? clienteNomeFixo,
  }) {
    final idFixo = clienteIdFixo?.trim();
    final nomeFixo = clienteNomeFixo?.trim();
    state = state.copyWith(
      clienteIdFixo: (idFixo != null && idFixo.isNotEmpty) ? idFixo : null,
      laudoProdutor: (nomeFixo != null && nomeFixo.isNotEmpty)
          ? nomeFixo
          : state.laudoProdutor,
    );
  }

  // ── Gerência de colunas ────────────────────────────────────────────────

  void adicionarAnalise() {
    if (state.analises.length >= maxColunas) return;
    state = state.copyWith(
      analises: [...state.analises, AnaliseDraft.empty()],
      issueCursor: 0,
      clearHighlightedCell: true,
    );
    _refreshValidation();
  }

  void removerAnalise(int index) {
    if (state.analises.length <= 1) return;
    final updated = [...state.analises]..removeAt(index);
    state = state.copyWith(
      analises: updated,
      issueCursor: 0,
      clearHighlightedCell: true,
    );
    _refreshValidation();
  }

  void atualizarCampo(int index, String campo, dynamic valor) {
    final texto = valor?.toString() ?? '';
    final coordenadas = CoordinateFormatter.parseCombined(texto);

    final updated = [...state.analises];
    if (texto.trim().isEmpty && (campo == 'latitude' || campo == 'longitude')) {
      updated[index] =
          updated[index].withField('latitude', '').withField('longitude', '');
    } else if (coordenadas != null &&
        (campo == 'latitude' || campo == 'longitude')) {
      updated[index] = updated[index]
          .withField(
            'latitude',
            coordenadas.latitude.toStringAsFixed(8),
          )
          .withField(
            'longitude',
            coordenadas.longitude.toStringAsFixed(8),
          );
    } else {
      updated[index] = updated[index].withField(campo, texto);
    }
    state = state.copyWith(
      analises: updated,
      clearError: true,
    );
    _refreshValidation();
  }

  void atualizarLaudoProdutor(String valor) {
    state = state.copyWith(
      laudoProdutor: valor,
      clearError: true,
    );
  }

  void atualizarLaudoFazenda(String valor) {
    state = state.copyWith(
      laudoFazenda: valor,
      clearError: true,
    );
  }

  void atualizarLaudoLaboratorio(String valor) {
    state = state.copyWith(
      laudoLaboratorio: valor,
      issueCursor: 0,
      clearHighlightedCell: true,
      clearError: true,
    );
    _refreshValidation();
  }

  void atualizarLaudoSafra(String valor) {
    state = state.copyWith(
      laudoSafra: valor,
      clearError: true,
    );
  }

  Future<String?> capturarGps(int analiseIndex) async {
    try {
      final location = await _locationService.capturar();
      atualizarCampo(
        analiseIndex,
        'latitude',
        location.latitude.toStringAsFixed(8),
      );
      atualizarCampo(
        analiseIndex,
        'longitude',
        location.longitude.toStringAsFixed(8),
      );
      atualizarCampo(analiseIndex, 'descricaoLocal', location.enderecoResumido);
      return null;
    } on LocationException catch (e) {
      return e.message;
    } catch (_) {
      return 'Não foi possível capturar o GPS agora. Tente novamente.';
    }
  }

  // ── Derivados ──────────────────────────────────────────────────────────

  Map<String, double> calcularDerivados(AnaliseDraft analise) {
    return _calc.call({
      'ca': analise.doubleValue('ca'),
      'mg': analise.doubleValue('mg'),
      'k': analise.doubleValue('k'),
      'na': analise.doubleValue('na') ?? 0.0,
      'al': analise.doubleValue('al'),
      'hMaisAl': analise.doubleValue('hMaisAl'),
    });
  }

  List<Map<String, double>> get todosDerivados =>
      state.analises.map(calcularDerivados).toList();

  // ── Importação ─────────────────────────────────────────────────────────

  /// Carrega dados importados de um laboratório.
  /// Cada item da lista é um mapa com chaves canônicas.
  void carregarDeImportacao(List<Map<String, dynamic>> dados) {
    if (dados.isEmpty) return;
    final drafts = dados.map(AnaliseDraft.fromImportMap).toList();
    state = state.copyWith(
      analises: drafts,
      issueCursor: 0,
      clearHighlightedCell: true,
      clearError: true,
    );
    _refreshValidation();
  }

  /// Converte uma [AnaliseSolo] importada para o formato de rascunho.
  void carregarDeAnaliseSolo(List<AnaliseSolo> analises) {
    if (analises.isEmpty) return;

    final first = analises.first;
    final drafts = analises.map(AnaliseDraft.fromAnaliseSolo).toList();
    state = state.copyWith(
      analises: drafts,
      laudoProdutor: first.produtor,
      laudoFazenda: first.fazenda,
      laudoLaboratorio: first.laboratorio,
      laudoSafra: first.safra,
      issueCursor: 0,
      clearHighlightedCell: true,
      clearError: true,
    );
    _refreshValidation();
  }

  ValidationIssue? destacarProximaCelulaInvalida() {
    final ordered = [
      ...state.validation.issues
          .where((i) => i.severity == ValidationSeverity.error),
      ...state.validation.issues
          .where((i) => i.severity == ValidationSeverity.warning),
    ]..sort((a, b) {
        if (a.columnIndex != b.columnIndex) {
          return a.columnIndex.compareTo(b.columnIndex);
        }
        return a.fieldLabel.compareTo(b.fieldLabel);
      });
    if (ordered.isEmpty) return null;

    final cursor = state.issueCursor % ordered.length;
    final issue = ordered[cursor];
    state = state.copyWith(
      highlightedCellKey: issue.cellKey,
      issueCursor: cursor + 1,
    );
    return issue;
  }

  // ── Persistência ───────────────────────────────────────────────────────

  String? validarParaSalvar() {
    _refreshValidation();
    return _validarAntesDeSalvar();
  }

  List<AnaliseSolo> montarAnalisesParaSalvar() {
    _refreshValidation();
    final total = state.analises.length;
    final analisesParaSalvar = <AnaliseSolo>[];

    for (var i = 0; i < total; i++) {
      final draftOriginal = state.analises[i];
      final normalizedFields = i < state.validation.normalizedColumns.length
          ? state.validation.normalizedColumns[i]
          : draftOriginal.fields;
      final draft = draftOriginal.copyWith(fields: normalizedFields);

      analisesParaSalvar.add(
        draft.toEntity(
          uuid: _uuid,
          laudoProdutor: state.laudoProdutor,
          laudoFazenda: state.laudoFazenda,
          laudoLaboratorio: state.laudoLaboratorio,
          laudoSafra: state.laudoSafra,
          validationSnapshot: state.validation.metadataForColumn(i),
        ),
      );
    }

    return analisesParaSalvar;
  }

  Future<SaveBatchResult> salvarImportadas(List<AnaliseSolo> analises) async {
    if (state.isSaving) {
      throw const SaveBatchException(
        code: SaveBatchCode.saveInProgress,
        message: 'Ainda processando o último envio. Aguarde e tente novamente.',
      );
    }

    if (analises.isEmpty) {
      throw const SaveBatchException(
        code: SaveBatchCode.saveAtomicFailed,
        message: 'Nenhuma análise válida foi encontrada para salvar.',
      );
    }

    state = state.copyWith(
      isSaving: true,
      clearError: true,
    );

    try {
      final persistence = _ref.read(analisePersistenceGatewayProvider);
      final result = await persistence.salvarLote(analises);

      if (result.status != SaveBatchStatus.committed ||
          result.savedCount != analises.length) {
        throw SaveBatchException(
          code: SaveBatchCode.saveAtomicFailed,
          message:
              'Importação parcial bloqueada: ${result.savedCount} de ${analises.length} amostras foram confirmadas.',
          batchId: result.batchId,
          idempotencyKey: result.idempotencyKey,
        );
      }

      await persistence.recarregar();
      state = state.copyWith(
        isSaving: false,
        clearError: true,
      );
      return result;
    } catch (e, st) {
      debugPrint('Falha ao salvar importação: $e');
      debugPrintStack(stackTrace: st);
      state = state.copyWith(
        isSaving: false,
        error: _mapearErroSalvar(e),
      );
      rethrow;
    }
  }

  Future<bool> salvar({List<AnaliseSolo>? analisesPreparadas}) async {
    if (state.isSaving) return false;
    final telemetry = _ref.read(analiseTelemetryProvider);
    final operationId = telemetry.newOperationId();
    final saveWatch = Stopwatch()..start();

    List<AnaliseSolo> analisesParaSalvar;
    if (analisesPreparadas != null) {
      analisesParaSalvar = analisesPreparadas;
    } else {
      _refreshValidation();

      telemetry.emit(
        eventName: AnaliseTelemetryEvents.saveStarted,
        operationId: operationId,
        labId: state.laudoLaboratorio.trim().isEmpty
            ? null
            : state.laudoLaboratorio,
        columnCount: state.analises.length,
        status: 'started',
      );

      final erroValidacao = _validarAntesDeSalvar();
      if (erroValidacao != null) {
        telemetry.emit(
          eventName: AnaliseTelemetryEvents.saveValidationBlocked,
          operationId: operationId,
          labId: state.laudoLaboratorio.trim().isEmpty
              ? null
              : state.laudoLaboratorio,
          columnCount: state.analises.length,
          status: 'blocked',
          durationMs: saveWatch.elapsedMilliseconds,
          errorCode: 'SAVE_VALIDATION_BLOCKED',
          context: <String, Object?>{
            'issues': state.validation.issues.length,
            'errors': state.validation.totalErrors,
            'warnings': state.validation.totalWarnings,
          },
        );
        state = state.copyWith(
          isSaving: false,
          error: erroValidacao,
        );
        return false;
      }

      analisesParaSalvar = montarAnalisesParaSalvar();
    }

    if (analisesPreparadas != null) {
      telemetry.emit(
        eventName: AnaliseTelemetryEvents.saveStarted,
        operationId: operationId,
        labId: state.laudoLaboratorio.trim().isEmpty
            ? null
            : state.laudoLaboratorio,
        columnCount: analisesParaSalvar.length,
        status: 'started',
      );
    }

    state = state.copyWith(
      isSaving: true,
      clearError: true,
    );
    try {
      final persistence = _ref.read(analisePersistenceGatewayProvider);

      telemetry.emit(
        eventName: AnaliseTelemetryEvents.savePersisting,
        operationId: operationId,
        labId: state.laudoLaboratorio.trim().isEmpty
            ? null
            : state.laudoLaboratorio,
        columnCount: analisesParaSalvar.length,
        status: 'persisting',
      );

      final result = await persistence.salvarLote(analisesParaSalvar);
      if (result.isReplay ||
          result.code == SaveBatchCode.saveIdempotentReplay) {
        telemetry.emit(
          eventName: AnaliseTelemetryEvents.saveIdempotentReplay,
          operationId: operationId,
          labId: state.laudoLaboratorio,
          columnCount: analisesParaSalvar.length,
          batchId: result.batchId,
          idempotencyKeyHash: telemetry.hashIdentifier(result.idempotencyKey),
          status: result.status.name,
          durationMs: saveWatch.elapsedMilliseconds,
          errorCode: 'SAVE_IDEMPOTENT_REPLAY',
          context: <String, Object?>{
            'strategy': result.strategy.name,
            'savedCount': result.savedCount,
          },
        );
      }
      if (result.status != SaveBatchStatus.committed) {
        throw SaveBatchException(
          code: SaveBatchCode.saveAtomicFailed,
          message: 'Lote não finalizou em estado committed.',
          batchId: result.batchId,
          idempotencyKey: result.idempotencyKey,
        );
      }

      telemetry.emit(
        eventName: AnaliseTelemetryEvents.saveCommitted,
        operationId: operationId,
        labId: state.laudoLaboratorio,
        columnCount: analisesParaSalvar.length,
        batchId: result.batchId,
        idempotencyKeyHash: telemetry.hashIdentifier(result.idempotencyKey),
        status: result.status.name,
        durationMs: saveWatch.elapsedMilliseconds,
        context: <String, Object?>{
          'strategy': result.strategy.name,
          'savedCount': result.savedCount,
          'replay': result.isReplay,
        },
      );
      await persistence.recarregar();
      state = state.copyWith(
        isSaving: false,
        clearError: true,
      );
      return true;
    } catch (e, st) {
      final saveCode = _saveErrorCode(e);
      final saveEvent = saveCode == 'SAVE_COMPENSATED'
          ? AnaliseTelemetryEvents.saveCompensated
          : AnaliseTelemetryEvents.saveFailed;
      String? batchId;
      String? idempotencyKeyHash;
      if (e is SaveBatchException) {
        batchId = e.batchId;
        idempotencyKeyHash = e.idempotencyKey == null
            ? null
            : telemetry.hashIdentifier(e.idempotencyKey!);
      }
      telemetry.emit(
        eventName: saveEvent,
        operationId: operationId,
        labId: state.laudoLaboratorio.trim().isEmpty
            ? null
            : state.laudoLaboratorio,
        columnCount: state.analises.length,
        batchId: batchId,
        idempotencyKeyHash: idempotencyKeyHash,
        status: 'failed',
        durationMs: saveWatch.elapsedMilliseconds,
        errorCode: saveCode,
        context: <String, Object?>{
          'message': e.toString(),
        },
      );
      debugPrint('Falha ao salvar análise: $e');
      debugPrintStack(stackTrace: st);
      state = state.copyWith(
        isSaving: false,
        error: _mapearErroSalvar(e),
      );
      return false;
    } finally {
      saveWatch.stop();
    }
  }

  void _refreshValidation() {
    final validation = _validator.validate(
      drafts: state.analises,
      labDisplayName: state.laudoLaboratorio,
    );
    final keepHighlight = state.highlightedCellKey != null &&
        validation.issues
            .any((issue) => issue.cellKey == state.highlightedCellKey);
    state = state.copyWith(
      validation: validation,
      clearHighlightedCell: !keepHighlight,
    );
  }

  String? _validarAntesDeSalvar() {
    final produtor = state.laudoProdutor.trim();
    final fazenda = state.laudoFazenda.trim();
    final laboratorio = state.laudoLaboratorio.trim();
    final safra = state.laudoSafra.trim();
    final vinculoClienteFixo = state.clienteIdFixo?.trim().isNotEmpty == true;

    if (produtor.trim().isEmpty) return 'Informe o produtor antes de salvar.';
    if (fazenda.isEmpty && !vinculoClienteFixo) {
      return 'Informe a fazenda antes de salvar.';
    }
    if (laboratorio.isEmpty) return 'Selecione o laboratório antes de salvar.';
    if (safra.isEmpty) return 'Informe a safra antes de salvar.';

    if (state.analises.isEmpty) {
      return 'Adicione ao menos uma análise.';
    }

    return null; // avisos de validação não bloqueiam o salvamento
  }

  String _mapearErroSalvar(Object erro) {
    if (erro is SaveBatchException) {
      switch (erro.code) {
        case SaveBatchCode.saveAtomicFailed:
          return 'Falha ao persistir o lote. Tente novamente.';
        case SaveBatchCode.saveCompensated:
          return 'Falha durante o salvar, mas a compensação evitou estado parcial.';
        case SaveBatchCode.saveIdempotentReplay:
          return 'Reenvio detectado: lote já salvo anteriormente.';
        case SaveBatchCode.saveInProgress:
          return 'Ainda processando o último envio. Aguarde e tente novamente.';
      }
    }

    final raw = erro.toString().replaceFirst('Exception: ', '').trim();
    final msg = raw.toLowerCase();

    if (msg.contains('permission-denied') ||
        msg.contains('missing or insufficient permissions')) {
      return 'Erro de permissão no servidor. Tente novamente.';
    }

    if (msg.contains('unauthenticated') ||
        msg.contains('não autenticado') ||
        msg.contains('sessão expirada')) {
      return 'Sessão expirada. Entre novamente para salvar.';
    }

    if (msg.contains('unavailable') ||
        msg.contains('network') ||
        msg.contains('socket') ||
        msg.contains('timeout')) {
      return 'Falha de conexão. Verifique sua internet e tente novamente.';
    }

    if (raw.isEmpty) return 'Erro ao salvar. Tente novamente.';
    return raw;
  }

  String _saveErrorCode(Object erro) {
    if (erro is SaveBatchException) {
      return switch (erro.code) {
        SaveBatchCode.saveAtomicFailed => 'SAVE_ATOMIC_FAILED',
        SaveBatchCode.saveCompensated => 'SAVE_COMPENSATED',
        SaveBatchCode.saveIdempotentReplay => 'SAVE_IDEMPOTENT_REPLAY',
        SaveBatchCode.saveInProgress => 'SAVE_IN_PROGRESS',
      };
    }
    final raw = erro.toString().toLowerCase();
    if (raw.contains('timeout') ||
        raw.contains('socket') ||
        raw.contains('network')) {
      return 'SAVE_NETWORK_ERROR';
    }
    return 'SAVE_UNKNOWN_ERROR';
  }
}

// ── Provider ────────────────────────────────────────────────────────────────

final novaAnaliseControllerProvider = StateNotifierProvider.family
    .autoDispose<NovaAnaliseController, NovaAnaliseState, AnaliseSolo?>(
  (ref, analiseParaEditar) =>
      NovaAnaliseController(ref, analiseParaEditar: analiseParaEditar),
);
