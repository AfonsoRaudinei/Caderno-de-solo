import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:soloforte/core/theme/app_theme.dart';
import 'package:soloforte/core/widgets/app_visual_components.dart';
import 'package:soloforte/features/analise/domain/validation/analise_data_contract.dart';
import 'package:soloforte/features/analise/presentation/flows/analise_map_selection_flow.dart';
import 'package:soloforte/features/analise/presentation/formatters/analise_number_formatter.dart';
import 'package:soloforte/features/analise/presentation/formatters/coordinate_formatter.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_detail_palette.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_field_edit_sheet.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_field_row.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_manual_form_sections.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_map_action_row.dart';
import 'package:soloforte/features/analise/presentation/widgets/analise_section_title.dart';

class AnaliseManualFormWidget extends StatelessWidget {
  final Map<String, dynamic> fields;
  final Map<String, double> derivados;
  final void Function(String campo, String valor) onCampoChanged;
  final Future<void> Function(LatLng point)? onMapPointSelected;
  final String laboratorio;
  final ValidationSnapshot validation;
  final String? highlightedFieldKey;
  final String? analiseIdForMap;
  final bool lockTalhao;

  const AnaliseManualFormWidget({
    super.key,
    required this.fields,
    required this.derivados,
    required this.onCampoChanged,
    this.onMapPointSelected,
    this.laboratorio = '',
    this.validation = ValidationSnapshot.empty,
    this.highlightedFieldKey,
    this.analiseIdForMap,
    this.lockTalhao = false,
  });

  static const int _columnIndex = 0;

  @override
  Widget build(BuildContext context) {
    final palette = AnaliseDetailPalette.of(context);
    final sections = visibleManualSectionsForLab(laboratorio);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) ...[
            const SizedBox(height: 20),
            Divider(color: palette.divider),
            const SizedBox(height: 4),
          ],
          _buildSection(context, sections[i], palette),
        ],
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildSection(
    BuildContext context,
    AnaliseManualSectionDef section,
    AnaliseDetailPalette palette,
  ) {
    final children = <Widget>[
      AnaliseSectionTitle(title: section.title, palette: palette),
      const SizedBox(height: 8),
      for (final field in section.fields) _buildField(context, field, palette),
    ];

    if (section.wrapInSurface) {
      return AppSurface(showBorder: true, child: Column(children: children));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  Widget _buildField(
    BuildContext context,
    AnaliseManualFieldDef field,
    AnaliseDetailPalette palette,
  ) {
    switch (field.kind) {
      case AnaliseManualFieldKind.mapAction:
        return _buildMapAction(context, palette);
      case AnaliseManualFieldKind.calc:
        return AnaliseFieldRow(
          label: field.label,
          value: _formatCalc(field.calcKey!),
          palette: palette,
        );
      case AnaliseManualFieldKind.latLong:
        return _buildLatLongRow(context, palette);
      case AnaliseManualFieldKind.text:
      case AnaliseManualFieldKind.number:
        return _buildEditableRow(context, field, palette);
    }
  }

  Widget _buildMapAction(BuildContext context, AnaliseDetailPalette palette) {
    final hasCoords = _hasCoordinates();
    return AnaliseMapActionRow(
      label: 'Ir ao mapa',
      value: hasCoords ? 'Alterar ponto' : 'Selecionar ponto',
      palette: palette,
      onTap: () => _openMapSelection(context),
    );
  }

  Widget _buildLatLongRow(
    BuildContext context,
    AnaliseDetailPalette palette,
  ) {
    final value = CoordinateFormatter.formatCombined(
      _parseNullableNumber(fields['latitude']),
      _parseNullableNumber(fields['longitude']),
    );
    final issue = validation.issueForCell(_columnIndex, 'latitude') ??
        validation.issueForCell(_columnIndex, 'longitude');

    return AnaliseFieldRow(
      label: 'Lat/Long',
      value: value,
      palette: palette,
      fieldKey: 'latLong',
      hasError: issue?.severity == ValidationSeverity.error,
      hasWarning: issue?.severity == ValidationSeverity.warning,
      onTap: () => _editLatLong(context),
    );
  }

  Widget _buildEditableRow(
    BuildContext context,
    AnaliseManualFieldDef field,
    AnaliseDetailPalette palette,
  ) {
    if (lockTalhao && field.key == 'talhao') {
      return AnaliseFieldRow(
        label: field.label,
        value: fields[field.key]?.toString() ?? '',
        palette: palette,
      );
    }

    final raw = fields[field.key]?.toString() ?? '';
    final issue = validation.issueForCell(_columnIndex, field.key);
    final highlighted = highlightedFieldKey == field.key ||
        highlightedFieldKey == '$_columnIndex:${field.key}';

    return DecoratedBox(
      decoration: highlighted
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary,
                width: 1.2,
              ),
            )
          : const BoxDecoration(),
      child: AnaliseFieldRow(
        label: field.label,
        value: raw,
        palette: palette,
        fieldKey: field.key,
        hasError: issue?.severity == ValidationSeverity.error,
        hasWarning: issue?.severity == ValidationSeverity.warning,
        onTap: () => _editField(context, field, raw),
      ),
    );
  }

  Future<void> _editField(
    BuildContext context,
    AnaliseManualFieldDef field,
    String currentValue,
  ) async {
    final isText = field.kind == AnaliseManualFieldKind.text;
    final newValue = await showAnaliseFieldEditSheet(
      context: context,
      label: field.label,
      currentValue: currentValue,
      isText: isText,
    );
    if (newValue == null) return;
    onCampoChanged(field.key, newValue);
  }

  Future<void> _editLatLong(BuildContext context) async {
    final current = CoordinateFormatter.formatCombined(
      _parseNullableNumber(fields['latitude']),
      _parseNullableNumber(fields['longitude']),
    );
    final newValue = await showAnaliseLatLongEditSheet(
      context: context,
      currentValue: current,
    );
    if (newValue == null) return;

    if (newValue.trim().isEmpty) {
      onCampoChanged('latitude', '');
      onCampoChanged('longitude', '');
      return;
    }

    if (!context.mounted) return;
    final coordinates = parseLatLongEditResult(context, newValue);
    if (coordinates == null) return;

    onCampoChanged(
      'latitude',
      coordinates.latitude.toStringAsFixed(8),
    );
    onCampoChanged(
      'longitude',
      coordinates.longitude.toStringAsFixed(8),
    );
  }

  Future<void> _openMapSelection(BuildContext context) async {
    final point = await AnaliseMapSelectionFlow.selecionarPonto(
      context,
      analiseId: analiseIdForMap,
    );
    if (point == null) return;

    if (onMapPointSelected != null) {
      await onMapPointSelected!(point);
      return;
    }

    onCampoChanged('latitude', point.latitude.toStringAsFixed(8));
    onCampoChanged('longitude', point.longitude.toStringAsFixed(8));
  }

  bool _hasCoordinates() {
    final lat = fields['latitude']?.toString().trim() ?? '';
    final lng = fields['longitude']?.toString().trim() ?? '';
    return lat.isNotEmpty && lng.isNotEmpty;
  }

  String _formatCalc(String key) {
    final value = derivados[key];
    if (value == null) return '';
    if (key == 'vPct' || key == 'mPct' || key.endsWith('PctT')) {
      return AnaliseNumberFormatter.formatDecimal(value, decimals: 0);
    }
    if (key.startsWith('rel')) {
      return AnaliseNumberFormatter.formatDecimal(value, decimals: 1);
    }
    return AnaliseNumberFormatter.formatDecimal(value);
  }

  num? _parseNullableNumber(Object? raw) {
    final value = raw?.toString().trim();
    if (value == null || value.isEmpty) return null;
    return num.tryParse(value.replaceAll(',', '.'));
  }
}
