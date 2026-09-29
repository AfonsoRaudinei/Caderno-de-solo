import 'package:soloforte/data/lab_templates/exata_brasil_template.dart';
import 'package:soloforte/data/lab_templates/ibra_template.dart';
import 'package:soloforte/data/lab_templates/mb_template.dart';
import 'package:soloforte/data/lab_templates/sellar_template.dart';

enum AnaliseManualFieldKind {
  text,
  number,
  latLong,
  mapAction,
  calc,
}

class AnaliseManualFieldDef {
  final String key;
  final String label;
  final AnaliseManualFieldKind kind;
  final String? calcKey;

  const AnaliseManualFieldDef({
    required this.key,
    required this.label,
    this.kind = AnaliseManualFieldKind.number,
    this.calcKey,
  });

  const AnaliseManualFieldDef.calc({
    required this.calcKey,
    required this.label,
  })  : key = '',
        kind = AnaliseManualFieldKind.calc;
}

class AnaliseManualSectionDef {
  final String title;
  final List<AnaliseManualFieldDef> fields;
  final bool wrapInSurface;

  const AnaliseManualSectionDef(
    this.title,
    this.fields, {
    this.wrapInSurface = false,
  });
}

const List<AnaliseManualSectionDef> analiseManualSections = [
  AnaliseManualSectionDef(
    'Localização',
    [
      AnaliseManualFieldDef(
        key: 'latLong',
        label: 'Lat/Long',
        kind: AnaliseManualFieldKind.latLong,
      ),
      AnaliseManualFieldDef(
        key: 'mapAction',
        label: 'Ir ao mapa',
        kind: AnaliseManualFieldKind.mapAction,
      ),
      AnaliseManualFieldDef(
        key: 'descricaoLocal',
        label: 'Descrição',
        kind: AnaliseManualFieldKind.text,
      ),
    ],
    wrapInSurface: true,
  ),
  AnaliseManualSectionDef('Composição Física', [
    AnaliseManualFieldDef(key: 'argila', label: 'Argila (g/kg)'),
    AnaliseManualFieldDef(key: 'silte', label: 'Silte (g/kg)'),
    AnaliseManualFieldDef(key: 'areiaTotal', label: 'Areia Total (g/kg)'),
    AnaliseManualFieldDef(
      key: 'profundidade',
      label: 'Profundidade',
      kind: AnaliseManualFieldKind.text,
    ),
  ]),
  AnaliseManualSectionDef('pH', [
    AnaliseManualFieldDef(key: 'phAgua', label: 'pH Água'),
    AnaliseManualFieldDef(key: 'phSmp', label: 'pH SMP'),
    AnaliseManualFieldDef(key: 'phCaCl2', label: 'pH CaCl₂'),
  ]),
  AnaliseManualSectionDef('Matéria Orgânica', [
    AnaliseManualFieldDef(key: 'materiaOrganica', label: 'M.O. (dag/kg)'),
    AnaliseManualFieldDef(
      key: 'carbonoOrganico',
      label: 'C Orgânico (dag/kg)',
    ),
  ]),
  AnaliseManualSectionDef('Fósforo', [
    AnaliseManualFieldDef(key: 'pMehlich', label: 'P Mehlich (mg/dm³)'),
    AnaliseManualFieldDef(key: 'pResina', label: 'P Resina (mg/dm³)'),
    AnaliseManualFieldDef(key: 'pRem', label: 'P-rem (mg/L)'),
  ]),
  AnaliseManualSectionDef('Enxofre', [
    AnaliseManualFieldDef(key: 's020', label: 'S 0-20 (mg/dm³)'),
    AnaliseManualFieldDef(key: 's2040', label: 'S 20-40 (mg/dm³)'),
  ]),
  AnaliseManualSectionDef('Macronutrientes', [
    AnaliseManualFieldDef(key: 'k', label: 'Potássio (cmolc/dm³)'),
    AnaliseManualFieldDef(key: 'ca', label: 'Cálcio (cmolc/dm³)'),
    AnaliseManualFieldDef(key: 'mg', label: 'Magnésio (cmolc/dm³)'),
    AnaliseManualFieldDef(key: 'al', label: 'Alumínio (cmolc/dm³)'),
    AnaliseManualFieldDef(key: 'hMaisAl', label: 'H+Al (cmolc/dm³)'),
    AnaliseManualFieldDef(key: 'na', label: 'Sódio (cmolc/dm³)'),
  ]),
  AnaliseManualSectionDef('Bases e CTC', [
    AnaliseManualFieldDef.calc(calcKey: 'sb', label: 'SB (cmolc/dm³)'),
    AnaliseManualFieldDef.calc(
        calcKey: 'ctcTotal', label: 'CTC(T) (cmolc/dm³)'),
    AnaliseManualFieldDef.calc(
      calcKey: 'ctcEfetiva',
      label: 'CTC(e) (cmolc/dm³)',
    ),
    AnaliseManualFieldDef.calc(calcKey: 'vPct', label: 'V% (%)'),
    AnaliseManualFieldDef.calc(calcKey: 'mPct', label: 'm% (%)'),
  ]),
  AnaliseManualSectionDef('Saturação das Bases', [
    AnaliseManualFieldDef.calc(calcKey: 'caPctT', label: 'Ca/T (%)'),
    AnaliseManualFieldDef.calc(calcKey: 'mgPctT', label: 'Mg/T (%)'),
    AnaliseManualFieldDef.calc(calcKey: 'kPctT', label: 'K/T (%)'),
    AnaliseManualFieldDef.calc(calcKey: 'hAlPctT', label: 'H+Al/T (%)'),
  ]),
  AnaliseManualSectionDef('Relações entre Bases', [
    AnaliseManualFieldDef.calc(calcKey: 'relCaMg', label: 'Ca/Mg'),
    AnaliseManualFieldDef.calc(calcKey: 'relCaK', label: 'Ca/K'),
    AnaliseManualFieldDef.calc(calcKey: 'relMgK', label: 'Mg/K'),
    AnaliseManualFieldDef.calc(calcKey: 'relCaMgT', label: '(Ca+Mg)/T (%)'),
  ]),
  AnaliseManualSectionDef('Micronutrientes (mg/dm³)', [
    AnaliseManualFieldDef(key: 'b', label: 'Boro'),
    AnaliseManualFieldDef(key: 'cu', label: 'Cobre'),
    AnaliseManualFieldDef(key: 'fe', label: 'Ferro'),
    AnaliseManualFieldDef(key: 'mn', label: 'Manganês'),
    AnaliseManualFieldDef(key: 'zn', label: 'Zinco'),
    AnaliseManualFieldDef(key: 'ni', label: 'Níquel'),
    AnaliseManualFieldDef(key: 'mo', label: 'Molibdênio'),
    AnaliseManualFieldDef(key: 'se', label: 'Selênio'),
  ]),
];

Set<String> visibleManualFieldKeysForLab(String laboratorioAtual) {
  const always = {
    'talhao',
    'numeroAmostra',
    'cultura',
    'latLong',
    'mapAction',
    'descricaoLocal',
    'profundidade',
  };

  final normalized = _normalizeLab(laboratorioAtual);
  final Set<String> raw;

  switch (normalized) {
    case 'sellar':
      raw = sellarFieldMap.values.toSet();
      break;
    case 'exata_brasil':
      raw = exataBrasilFieldMap.values.toSet();
      break;
    case 'ibra':
      raw = ibraFieldMap.values.toSet();
      break;
    case 'mb_agronegocios':
      raw = mbFieldMap.values.toSet();
      break;
    default:
      return {
        ...always,
        for (final section in analiseManualSections)
          for (final field in section.fields)
            if (field.kind != AnaliseManualFieldKind.calc &&
                field.kind != AnaliseManualFieldKind.mapAction)
              field.key,
      };
  }

  final canonical = raw.map(_toCanonicalFieldKey).toSet();
  return {...always, ...canonical};
}

List<AnaliseManualSectionDef> visibleManualSectionsForLab(
  String laboratorioAtual,
) {
  final visible = visibleManualFieldKeysForLab(laboratorioAtual);
  final sections = <AnaliseManualSectionDef>[];

  for (final section in analiseManualSections) {
    final fields = section.fields.where((field) {
      if (field.kind == AnaliseManualFieldKind.calc ||
          field.kind == AnaliseManualFieldKind.mapAction) {
        return true;
      }
      if (field.kind == AnaliseManualFieldKind.latLong) {
        return visible.contains('latLong');
      }
      return visible.contains(field.key);
    }).toList(growable: false);

    final hasCalc = fields.any((f) => f.kind == AnaliseManualFieldKind.calc);
    final hasInput = fields.any((f) => f.kind != AnaliseManualFieldKind.calc);
    if (!hasInput && !hasCalc) continue;

    sections.add(AnaliseManualSectionDef(
      section.title,
      fields,
      wrapInSurface: section.wrapInSurface,
    ));
  }

  return sections;
}

String _normalizeLab(String raw) {
  final v = raw.toLowerCase();
  if (v.contains('sellar')) return 'sellar';
  if (v.contains('exata')) return 'exata_brasil';
  if (v.contains('ibra')) return 'ibra';
  if (v.contains('mb')) return 'mb_agronegocios';
  return '';
}

String _toCanonicalFieldKey(String key) {
  switch (key) {
    case 'k_mgdm3':
    case 'k_mmolc':
      return 'k';
    case 'ca_mmolc':
      return 'ca';
    case 'mg_mmolc':
      return 'mg';
    case 'al_mmolc':
      return 'al';
    case 'hMaisAl_mmolc':
      return 'hMaisAl';
    case 'mo_gdm3':
    case 'mo_pct':
      return 'materiaOrganica';
    case 'cot_gdm3':
    case 'carbono_gdm3':
      return 'carbonoOrganico';
    case 'argila_pct':
      return 'argila';
    case 'silte_pct':
      return 'silte';
    case 'areiaTotal_pct':
      return 'areiaTotal';
    default:
      return key;
  }
}
