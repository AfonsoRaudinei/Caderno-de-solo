import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:soloforte/core/theme/app_colors.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/core/theme/app_theme.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';
import 'package:soloforte/features/analise/application/providers/analise_provider.dart';
import 'package:soloforte/features/analise/domain/entities/analise_solo.dart';
import 'package:soloforte/features/analise/domain/usecases/calcular_derivados_analise.dart';
import 'package:soloforte/features/mapa/domain/map_engine.dart';
import 'package:soloforte/features/mapa/providers/map_engine_provider.dart';
import 'package:soloforte/features/mapa/providers/mapa_analise_provider.dart';

class MapaPage extends ConsumerStatefulWidget {
  const MapaPage({
    super.key,
    this.initialAnaliseId,
    this.selectionMode = false,
  });

  final String? initialAnaliseId;
  final bool selectionMode;

  @override
  ConsumerState<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends ConsumerState<MapaPage> {
  static const LatLng _initialCenter = LatLng(-15.0, -53.0);
  static const double _initialZoom = 4.5;
  static const double _minZoom = 3.5;
  static const double _maxZoom = 18.0;
  static const _calc = CalcularDerivadosAnalise();

  final MapControllerAdapter _controller = MapControllerAdapter();
  LatLng _cameraCenter = _initialCenter;
  double _cameraZoom = _initialZoom;
  MapPin? _selectedPin;
  String? _focusAnaliseId;
  bool _focusRequestHandled = false;
  LatLng? _selectedLocation;

  @override
  void initState() {
    super.initState();
    _focusAnaliseId = _normalizeAnaliseId(widget.initialAnaliseId);
  }

  @override
  void didUpdateWidget(covariant MapaPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldId = _normalizeAnaliseId(oldWidget.initialAnaliseId);
    final newId = _normalizeAnaliseId(widget.initialAnaliseId);
    if (oldId != newId) {
      _focusAnaliseId = newId;
      _focusRequestHandled = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(mapEngineProvider);
    final targetAnaliseId = _normalizeAnaliseId(widget.initialAnaliseId);
    final pinsAsync = targetAnaliseId == null
        ? ref.watch(mapaAnaliseProvider)
        : ref.watch(mapaAnaliseFiltradaProvider(targetAnaliseId));
    final analises = ref.watch(analiseNotifierProvider).valueOrNull ?? [];
    final targetAnalise = targetAnaliseId == null
        ? null
        : _findAnaliseById(analises, targetAnaliseId);
    final basePins = pinsAsync.valueOrNull ?? const <MapPin>[];
    final pins = _pinsForCurrentMode(basePins, targetAnalise);
    final selectedAnalise = _selectedPin == null
        ? null
        : _findAnaliseById(analises, _selectedPin!.id);
    _tryFocusRequestedPin(pins);
    _clearSelectionWhenPinIsRemoved(pins);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: engine.buildMap(
              center: _initialCenter,
              zoom: _initialZoom,
              pins: pins,
              controller: _controller,
              onCameraChanged: _onCameraChanged,
              onMapTap: widget.selectionMode
                  ? (point) => _onMapTapSelection(point, targetAnalise)
                  : null,
              onPinTap: _onPinTap,
              selectedPinId: _selectedPin?.id,
            ),
          ),
          if (!widget.selectionMode &&
              !pinsAsync.hasError &&
              !(pinsAsync.isLoading && pins.isEmpty))
            Positioned(
              top: MediaQuery.paddingOf(context).top + 12,
              left: 16,
              right: 72,
              child: Align(
                alignment: Alignment.centerLeft,
                child: _MapStatusBadge(
                  icon: Icons.place_outlined,
                  text: switch (pins.length) {
                    0 => 'Nenhuma análise no mapa',
                    1 => '1 análise no mapa',
                    final n => '$n análises no mapa',
                  },
                ),
              ),
            ),
          if (widget.selectionMode) ...[
            Positioned(
              top: MediaQuery.paddingOf(context).top + 14,
              left: 16,
              right: 16,
              child: _MapStatusBadge(
                icon: Icons.add_location_alt_rounded,
                text: _selectedLocation == null
                    ? 'Toque no mapa para selecionar o ponto'
                    : 'Ponto selecionado',
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: MediaQuery.paddingOf(context).bottom + 24,
              child: _LocationSelectionActions(
                canConfirm: _selectedLocation != null,
                onCancel: () => Navigator.of(context).pop(),
                onConfirm: _confirmarSelecaoLocalizacao,
              ),
            ),
          ],
          Positioned(
            top: MediaQuery.paddingOf(context).top + 12,
            right: 14,
            child: Column(
              children: [
                _MapZoomControl(
                  onZoomIn: _aproximarMapa,
                  onZoomOut: _afastarMapa,
                ),
                const SizedBox(height: 10),
                _MapLocationButton(onPressed: _centralizarUsuario),
              ],
            ),
          ),
          if (pinsAsync.isLoading && pins.isEmpty)
            const Positioned(
              top: 24,
              left: 16,
              child: _MapStatusBadge(
                icon: Icons.hourglass_top_rounded,
                text: 'Carregando pontos...',
              ),
            ),
          if (pinsAsync.hasError)
            const Positioned(
              top: 24,
              left: 16,
              child: _MapStatusBadge(
                icon: Icons.warning_amber_rounded,
                text: 'Nao foi possivel carregar os pins',
                isError: true,
              ),
            ),
          if (_selectedPin != null && !widget.selectionMode)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: MediaQuery.sizeOf(context).height * 0.86,
              child: _AnaliseMapSheet(
                analise: selectedAnalise,
                pin: _selectedPin!,
                onClose: () => setState(() => _selectedPin = null),
              ),
            ),
        ],
      ),
    );
  }

  void _aproximarMapa() => _alterarZoom(1.0);

  void _afastarMapa() => _alterarZoom(-1.0);

  void _alterarZoom(double delta) {
    final novoZoom = (_cameraZoom + delta).clamp(_minZoom, _maxZoom).toDouble();
    if ((novoZoom - _cameraZoom).abs() < 0.0001) {
      return;
    }
    _controller.move(_cameraCenter, novoZoom);
    setState(() => _cameraZoom = novoZoom);
  }

  void _onCameraChanged(LatLng center, double zoom) {
    final centerInalterado =
        (center.latitude - _cameraCenter.latitude).abs() < 0.000001 &&
            (center.longitude - _cameraCenter.longitude).abs() < 0.000001;
    final zoomInalterado = (zoom - _cameraZoom).abs() < 0.0001;
    if (centerInalterado && zoomInalterado) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _cameraCenter = center;
      _cameraZoom = zoom;
    });
  }

  void _onPinTap(MapPin pin) {
    if (widget.selectionMode) {
      return;
    }
    const focusZoom = 11.5;
    final shouldZoom = _cameraZoom < focusZoom;
    if (shouldZoom) {
      _controller.move(pin.position, focusZoom);
    }
    setState(() {
      _selectedPin = pin;
      _cameraCenter = pin.position;
      if (shouldZoom) {
        _cameraZoom = focusZoom;
      }
    });
  }

  void _onMapTapSelection(LatLng point, AnaliseSolo? targetAnalise) {
    final previewPin = targetAnalise == null
        ? MapPin(
            id: 'manual-selection-preview',
            titulo: 'Ponto selecionado',
            position: point,
          )
        : pinFromAnaliseForPreview(targetAnalise, point);
    setState(() {
      _selectedLocation = point;
      _selectedPin = previewPin;
      _cameraCenter = point;
    });
  }

  void _confirmarSelecaoLocalizacao() {
    final selected = _selectedLocation;
    if (selected == null) {
      return;
    }
    Navigator.of(context).pop(selected);
  }

  String? _normalizeAnaliseId(String? id) {
    final value = id?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  void _tryFocusRequestedPin(List<MapPin> pins) {
    if (_focusRequestHandled) {
      return;
    }
    final targetId = _focusAnaliseId;
    if (targetId == null) {
      _focusRequestHandled = true;
      return;
    }
    if (pins.isEmpty) {
      return;
    }

    MapPin? target;
    for (final pin in pins) {
      if (pin.id == targetId) {
        target = pin;
        break;
      }
    }

    _focusRequestHandled = true;
    if (target == null) {
      return;
    }
    final targetPin = target;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      const targetZoom = 13.0;
      _controller.move(targetPin.position, targetZoom);
      setState(() {
        _selectedPin = targetPin;
        if (widget.selectionMode) {
          _selectedLocation = targetPin.position;
        }
        _cameraCenter = targetPin.position;
        _cameraZoom = targetZoom;
      });
    });
  }

  List<MapPin> _pinsForCurrentMode(
    List<MapPin> basePins,
    AnaliseSolo? targetAnalise,
  ) {
    if (!widget.selectionMode) {
      return basePins;
    }
    final selected = _selectedLocation;
    if (selected == null) {
      return basePins;
    }
    if (targetAnalise != null) {
      return [pinFromAnaliseForPreview(targetAnalise, selected)];
    }
    return [
      MapPin(
        id: 'manual-selection-preview',
        titulo: 'Ponto selecionado',
        position: selected,
      ),
    ];
  }

  void _clearSelectionWhenPinIsRemoved(List<MapPin> pins) {
    final selectedId = _selectedPin?.id;
    if (selectedId == null) {
      return;
    }
    final stillExists = pins.any((pin) => pin.id == selectedId);
    if (stillExists) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selectedPin == null) {
        return;
      }
      setState(() => _selectedPin = null);
    });
  }

  AnaliseSolo? _findAnaliseById(List<AnaliseSolo> analises, String id) {
    for (final analise in analises) {
      if (analise.id == id) {
        return analise;
      }
    }
    return null;
  }

  Future<void> _centralizarUsuario() async {
    final permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    final centroUsuario = LatLng(pos.latitude, pos.longitude);
    const zoomUsuario = 14.0;
    _controller.move(centroUsuario, zoomUsuario);
    setState(() {
      _cameraCenter = centroUsuario;
      _cameraZoom = zoomUsuario;
    });
  }
}

class _LocationSelectionActions extends StatelessWidget {
  const _LocationSelectionActions({
    required this.canConfirm,
    required this.onCancel,
    required this.onConfirm,
  });

  final bool canConfirm;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return _MapFloatingSurface(
      padding: const EdgeInsets.all(AppDimens.md),
      borderRadius: AppDimens.radius2xl,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onCancel,
              icon: const Icon(Icons.close_rounded),
              label: const Text('Cancelar'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.borderSoft),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimens.sm),
          Expanded(
            child: FilledButton.icon(
              onPressed: canConfirm ? onConfirm : null,
              icon: Icon(
                Icons.check_rounded,
                color: canConfirm ? Colors.white : AppColors.textTertiary,
              ),
              label: Text(canConfirm ? 'Usar ponto' : 'Selecione'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: AppColors.primary,
                disabledBackgroundColor:
                    AppColors.borderSoft.withValues(alpha: 0.72),
                disabledForegroundColor: AppColors.textTertiary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapFloatingSurface extends StatelessWidget {
  const _MapFloatingSurface({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.borderRadius = AppDimens.radiusLg,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.bgPrimary.withValues(alpha: 0.76),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _MapStatusBadge extends StatelessWidget {
  const _MapStatusBadge({
    required this.icon,
    required this.text,
    this.isError = false,
  });

  final IconData icon;
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final bg = isError ? AppColors.bgError : AppColors.bgPrimary;
    final fg = isError ? AppColors.error : AppColors.textPrimary;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        border: Border.all(color: AppColors.borderSoft.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isError
                    ? AppColors.error.withValues(alpha: 0.12)
                    : AppColors.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 15, color: fg),
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: AppTextStyles.caption.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnaliseMapSheet extends StatelessWidget {
  const _AnaliseMapSheet({
    required this.analise,
    required this.pin,
    required this.onClose,
  });

  final AnaliseSolo? analise;
  final MapPin pin;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 88;

    return DraggableScrollableSheet(
      initialChildSize: 0.46,
      minChildSize: 0.24,
      maxChildSize: 1.0,
      builder: (context, scrollController) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppDimens.radius2xl),
            ),
            border: Border.all(
              color: AppColors.bgPrimary.withValues(alpha: 0.82),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.10),
                blurRadius: 30,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppDimens.radius2xl),
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.fromLTRB(18, 10, 18, bottomPadding),
              child: analise == null
                  ? _PinFallbackDetails(pin: pin, onClose: onClose)
                  : _AnaliseDetailsContent(analise: analise!, onClose: onClose),
            ),
          ),
        );
      },
    );
  }
}

class _AnaliseDetailsContent extends StatelessWidget {
  const _AnaliseDetailsContent({
    required this.analise,
    required this.onClose,
  });

  final AnaliseSolo analise;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final derivados = _MapaPageState._calc.call({
      'ca': analise.ca,
      'mg': analise.mg,
      'k': analise.k,
      'na': analise.na,
      'al': analise.al,
      'hMaisAl': analise.hMaisAl,
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SheetHandle(onClose: onClose),
        _AnaliseMapHeader(analise: analise),
        const SizedBox(height: 14),
        _AnaliseDataSection(
          title: 'Composição Física',
          rows: [
            _DataRowSpec('Argila (g/kg)', _fmt(analise.argila)),
            _DataRowSpec('Silte (g/kg)', _fmt(analise.silte)),
            _DataRowSpec('Areia Total (g/kg)', _fmt(analise.areiaTotal)),
            _DataRowSpec('Profundidade', analise.profundidade),
          ],
        ),
        _AnaliseDataSection(
          title: 'pH',
          rows: [
            _DataRowSpec('pH Água', _fmt(analise.phAgua)),
            _DataRowSpec('pH SMP', _fmt(analise.phSmp)),
            _DataRowSpec('pH CaCl₂', _fmt(analise.phCaCl2)),
          ],
        ),
        _AnaliseDataSection(
          title: 'Matéria Orgânica',
          rows: [
            _DataRowSpec('MO (dag/kg)', _fmt(analise.materiaOrganica)),
            _DataRowSpec(
                'Carbono orgânico (dag/kg)', _fmt(analise.carbonoOrganico)),
          ],
        ),
        _AnaliseDataSection(
          title: 'Macronutrientes',
          rows: [
            _DataRowSpec(
              analise.pResina != null && analise.pMehlich == null
                  ? 'P Resina (mg/dm³)'
                  : 'P Mehlich (mg/dm³)',
              _fmt(analise.pResina ?? analise.pMehlich),
            ),
            _DataRowSpec('P Rem (mg/L)', _fmt(analise.pRem)),
            _DataRowSpec('Potássio (cmolc/dm³)', _fmt(analise.k)),
            _DataRowSpec('Cálcio (cmolc/dm³)', _fmt(analise.ca)),
            _DataRowSpec('Magnésio (cmolc/dm³)', _fmt(analise.mg)),
            _DataRowSpec('Sódio (cmolc/dm³)', _fmt(analise.na)),
            _DataRowSpec('S 0-20 (mg/dm³)', _fmt(analise.s020)),
            _DataRowSpec('S 20-40 (mg/dm³)', _fmt(analise.s2040)),
          ],
        ),
        _AnaliseDataSection(
          title: 'Acidez',
          rows: [
            _DataRowSpec('Alumínio (cmolc/dm³)', _fmt(analise.al)),
            _DataRowSpec('H+Al (cmolc/dm³)', _fmt(analise.hMaisAl)),
          ],
        ),
        _AnaliseDataSection(
          title: 'Calculados Automáticos',
          rows: [
            _DataRowSpec('SB', _fmt(derivados['sb'])),
            _DataRowSpec('CTC T', _fmt(derivados['ctcTotal'])),
            _DataRowSpec('CTC efetiva', _fmt(derivados['ctcEfetiva'])),
            _DataRowSpec('V%', _fmt(derivados['vPct'])),
            _DataRowSpec('m%', _fmt(derivados['mPct'])),
          ],
        ),
        _AnaliseDataSection(
          title: 'Micronutrientes (mg/dm³)',
          rows: [
            _DataRowSpec('Boro', _fmt(analise.b)),
            _DataRowSpec('Cobre', _fmt(analise.cu)),
            _DataRowSpec('Ferro', _fmt(analise.fe)),
            _DataRowSpec('Manganês', _fmt(analise.mn)),
            _DataRowSpec('Zinco', _fmt(analise.zn)),
            _DataRowSpec('Níquel', _fmt(analise.ni)),
            _DataRowSpec('Molibdênio', _fmt(analise.mo)),
            _DataRowSpec('Selênio', _fmt(analise.se)),
          ],
        ),
      ],
    );
  }

  String _fmt(num? value) => _formatDecimal(value);
}

class _AnaliseMapHeader extends StatelessWidget {
  const _AnaliseMapHeader({required this.analise});

  final AnaliseSolo analise;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;

    return Container(
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        border: Border.all(color: palette.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: palette.accent.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: analise.cultura.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                ),
                alignment: Alignment.center,
                child: Text(
                  analise.cultura.emoji,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Text(
                  analise.cultura.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headline.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: analise.cultura.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _HeaderLine(label: 'Talhão', value: analise.talhao),
          _HeaderLine(label: 'Amostra', value: analise.numeroAmostra),
          _HeaderLine(label: 'Produtor', value: analise.produtor),
          _HeaderLine(label: 'Fazenda', value: analise.fazenda),
          _HeaderLine(label: 'Safra', value: analise.safra),
          _HeaderLine(label: 'Laboratório', value: analise.laboratorio),
          _HeaderLine(label: 'Local', value: analise.descricaoLocal),
          _HeaderLine(
            label: 'Coordenadas',
            value: analise.latitude == null || analise.longitude == null
                ? null
                : '${analise.latitude!.toStringAsFixed(6)}, ${analise.longitude!.toStringAsFixed(6)}',
          ),
        ],
      ),
    );
  }
}

class _HeaderLine extends StatelessWidget {
  const _HeaderLine({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final text = _displayText(value);

    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            color: palette.textPrimary,
            fontSize: 14,
            height: 1.25,
          ),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );
  }
}

class _AnaliseDataSection extends StatelessWidget {
  const _AnaliseDataSection({
    required this.title,
    required this.rows,
  });

  final String title;
  final List<_DataRowSpec> rows;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;

    return Container(
      margin: const EdgeInsets.only(top: AppDimens.md),
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: palette.border.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTextStyles.label.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          ...rows.map((row) => _AnaliseDataRow(row: row)),
        ],
      ),
    );
  }
}

class _AnaliseDataRow extends StatelessWidget {
  const _AnaliseDataRow({required this.row});

  final _DataRowSpec row;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final isMissing = _isMissing(row.value);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              row.label,
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 15,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              isMissing ? 'Não informado' : row.value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: isMissing ? AppColors.warning : palette.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PinFallbackDetails extends StatelessWidget {
  const _PinFallbackDetails({
    required this.pin,
    required this.onClose,
  });

  final MapPin pin;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SheetHandle(onClose: onClose),
        Text(
          pin.titulo,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        _AnaliseDataSection(
          title: 'Resumo',
          rows: [
            _DataRowSpec('Amostra', pin.numeroAmostra ?? '-'),
            _DataRowSpec('Produtor', pin.produtor ?? '-'),
            _DataRowSpec('Fazenda', pin.fazenda ?? '-'),
            _DataRowSpec('Laboratório', pin.laboratorio ?? '-'),
            _DataRowSpec('Cultura', pin.cultura ?? '-'),
            _DataRowSpec('Safra', pin.safra ?? '-'),
            _DataRowSpec('Profundidade', pin.profundidade ?? '-'),
            _DataRowSpec('Local', pin.descricaoLocal ?? '-'),
            _DataRowSpec(
              'Coordenadas',
              '${pin.position.latitude.toStringAsFixed(6)}, ${pin.position.longitude.toStringAsFixed(6)}',
            ),
          ],
        ),
      ],
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 46,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _RoundMapButton(
              tooltip: 'Fechar',
              icon: Icons.close_rounded,
              onPressed: onClose,
              size: 34,
              iconSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundMapButton extends StatelessWidget {
  const _RoundMapButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.size = 52,
    this.iconSize = 24,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return _MapFloatingSurface(
      borderRadius: AppDimens.radiusPill,
      child: SizedBox.square(
        dimension: size,
        child: IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          icon: Icon(icon, color: AppColors.primary, size: iconSize),
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}

class _DataRowSpec {
  const _DataRowSpec(this.label, this.value);

  final String label;
  final String value;
}

String _displayText(String? value) {
  final text = value?.trim();
  if (text == null || text.isEmpty || text == '-' || text == 'N/A') {
    return 'Não informado';
  }
  return text;
}

bool _isMissing(String value) {
  final text = value.trim();
  return text.isEmpty || text == '-' || text == 'N/A' || text == 'null';
}

String _formatDecimal(
  num? value, {
  int decimals = 3,
  bool keepIntegers = true,
}) {
  if (value == null) return '-';

  final asDouble = value.toDouble();
  if (asDouble.isNaN || asDouble.isInfinite) return '-';

  if (keepIntegers && asDouble == asDouble.truncateToDouble()) {
    return asDouble.toStringAsFixed(0);
  }

  return asDouble.toStringAsFixed(decimals);
}

class _MapZoomControl extends StatelessWidget {
  const _MapZoomControl({
    required this.onZoomIn,
    required this.onZoomOut,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) {
    return _MapFloatingSurface(
      borderRadius: AppDimens.radiusPill,
      child: SizedBox(
        width: 52,
        height: 116,
        child: Column(
          children: [
            Expanded(
              child: IconButton(
                onPressed: onZoomIn,
                icon: const Icon(
                  CupertinoIcons.add,
                  size: 24,
                  color: AppColors.primary,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 13),
              height: 1,
              color: AppColors.borderSoft,
            ),
            Expanded(
              child: IconButton(
                onPressed: onZoomOut,
                icon: const Icon(
                  CupertinoIcons.minus,
                  size: 24,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapLocationButton extends StatelessWidget {
  const _MapLocationButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _MapFloatingSurface(
      borderRadius: AppDimens.radiusPill,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: const SizedBox.square(
          dimension: 52,
          child: Center(
            child: Icon(
              Icons.my_location_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
