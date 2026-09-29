import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:soloforte/features/analise/domain/entities/analise_solo.dart';
import 'package:soloforte/features/analise/domain/usecases/calcular_derivados_analise.dart';
import 'package:soloforte/features/analise/presentation/formatters/analise_number_formatter.dart';
import 'package:soloforte/features/analise/presentation/formatters/coordinate_formatter.dart';

/// Gera e compartilha PDF da ficha de análise de solo.
class AnalisePdfGenerator {
  AnalisePdfGenerator._();

  static const _calc = CalcularDerivadosAnalise();
  static const _logoAssetPath = 'assets/soloforte.png';

  static Future<void> gerarEExportar(AnaliseSolo analise) async {
    final logo = await _loadLogo();
    final derivados = _calc.call({
      'ca': analise.ca,
      'mg': analise.mg,
      'k': analise.k,
      'na': analise.na,
      'al': analise.al,
      'hMaisAl': analise.hMaisAl,
    });

    final pdf = pw.Document(
      title: 'Análise de Solo — ${_titulo(analise)}',
      author: 'Caderno de Solo · SoloForte',
      creator: 'SoloForte App',
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 40),
        header: (ctx) => _buildHeader(analise, ctx.pageNumber),
        footer: (ctx) => _buildFooter(ctx, logo),
        build: (ctx) => [
          _secao('IDENTIFICAÇÃO', _buildIdentificacao(analise)),
          pw.SizedBox(height: 16),
          _secao('LOCALIZAÇÃO', _buildLocalizacao(analise)),
          pw.SizedBox(height: 16),
          _secao('COMPOSIÇÃO FÍSICA', _buildComposicaoFisica(analise)),
          pw.SizedBox(height: 16),
          _secao('pH', _buildPh(analise)),
          pw.SizedBox(height: 16),
          _secao('MATÉRIA ORGÂNICA', _buildMateriaOrganica(analise)),
          pw.SizedBox(height: 16),
          _secao('FÓSFORO', _buildFosforo(analise)),
          pw.SizedBox(height: 16),
          _secao('ENXOFRE', _buildEnxofre(analise)),
          pw.SizedBox(height: 16),
          _secao('MACRONUTRIENTES', _buildMacronutrientes(analise)),
          pw.SizedBox(height: 16),
          _secao('BASES E CTC', _buildBasesECtc(analise, derivados)),
          pw.SizedBox(height: 16),
          _secao('SATURAÇÃO DAS BASES', _buildSaturacaoBases(derivados)),
          pw.SizedBox(height: 16),
          _secao('RELAÇÕES ENTRE BASES', _buildRelacoesBases(derivados)),
          pw.SizedBox(height: 16),
          _secao('MICRONUTRIENTES (mg/dm³)', _buildMicronutrientes(analise)),
        ],
      ),
    );

    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final talhaoSlug = _titulo(analise).replaceAll(RegExp(r'\s+'), '_');
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'analise_${talhaoSlug}_$stamp.pdf',
    );
  }

  static Future<pw.MemoryImage?> _loadLogo() async {
    try {
      final data = await rootBundle.load(_logoAssetPath);
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  static String _titulo(AnaliseSolo analise) {
    final talhao = analise.talhao.trim();
    return talhao.isEmpty ? 'Amostra de solo' : talhao;
  }

  static pw.Widget _buildHeader(AnaliseSolo analise, int pageNumber) {
    return pw.Container(
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: PdfColors.blueAccent700, width: 2),
        ),
      ),
      padding: const pw.EdgeInsets.only(bottom: 8),
      margin: const pw.EdgeInsets.only(bottom: 16),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'FICHA DE ANÁLISE DE SOLO',
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                _titulo(analise),
                style:
                    const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              ),
            ],
          ),
          pw.Text(
            'Pág. $pageNumber',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter(pw.Context ctx, pw.MemoryImage? logo) {
    return pw.Container(
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300)),
      ),
      padding: const pw.EdgeInsets.only(top: 6),
      margin: const pw.EdgeInsets.only(top: 12),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              if (logo != null) ...[
                pw.Container(
                  height: 18,
                  width: 36,
                  margin: const pw.EdgeInsets.only(right: 8),
                  child: pw.Image(logo, fit: pw.BoxFit.contain),
                ),
              ],
              pw.Text(
                'Caderno de Solo',
                style:
                    const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
              ),
            ],
          ),
          pw.Text(
            'Página ${ctx.pageNumber} de ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
          ),
        ],
      ),
    );
  }

  static pw.Widget _secao(String titulo, pw.Widget conteudo) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: pw.BoxDecoration(
            color: PdfColors.blue50,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            titulo,
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue800,
              letterSpacing: 0.8,
            ),
          ),
        ),
        pw.SizedBox(height: 8),
        conteudo,
      ],
    );
  }

  static pw.Widget _buildIdentificacao(AnaliseSolo analise) {
    return _tabela([
      ['Talhão', _texto(analise.talhao), 'Cultura', analise.cultura.label],
      [
        'Produtor',
        _texto(analise.produtor),
        'Fazenda',
        _texto(analise.fazenda)
      ],
      [
        'Nº Amostra',
        _texto(analise.numeroAmostra),
        'Safra',
        _texto(analise.safra),
      ],
      ['Laboratório', _texto(analise.laboratorio), '', ''],
    ]);
  }

  static pw.Widget _buildLocalizacao(AnaliseSolo analise) {
    final latLong = CoordinateFormatter.formatCombined(
      analise.latitude,
      analise.longitude,
    );
    return _tabela([
      [
        'Lat/Long',
        _texto(latLong.isEmpty ? null : latLong),
        'Descrição',
        _texto(analise.descricaoLocal),
      ],
    ]);
  }

  static pw.Widget _buildComposicaoFisica(AnaliseSolo analise) {
    return _tabela([
      [
        'Argila (g/kg)',
        _fmt(analise.argila),
        'Silte (g/kg)',
        _fmt(analise.silte)
      ],
      [
        'Areia Total (g/kg)',
        _fmt(analise.areiaTotal),
        'Profundidade',
        _texto(analise.profundidade),
      ],
    ]);
  }

  static pw.Widget _buildPh(AnaliseSolo analise) {
    return _tabela([
      ['pH Água', _fmt(analise.phAgua), 'pH SMP', _fmt(analise.phSmp)],
      ['pH CaCl₂', _fmt(analise.phCaCl2), '', ''],
    ]);
  }

  static pw.Widget _buildMateriaOrganica(AnaliseSolo analise) {
    return _tabela([
      [
        'M.O. (dag/kg)',
        _fmt(analise.materiaOrganica),
        'C Orgânico (dag/kg)',
        _fmt(analise.carbonoOrganico),
      ],
    ]);
  }

  static pw.Widget _buildFosforo(AnaliseSolo analise) {
    return _tabela([
      [
        'P Mehlich (mg/dm³)',
        _fmt(analise.pMehlich),
        'P Total (%)',
        _fmt(analise.pTotal),
      ],
      [
        'P Resina (mg/dm³)',
        _fmt(analise.pResina),
        'P-rem (mg/L)',
        _fmt(analise.pRem)
      ],
    ]);
  }

  static pw.Widget _buildEnxofre(AnaliseSolo analise) {
    return _tabela([
      [
        'S 0-20 (mg/dm³)',
        _fmt(analise.s020),
        'S 20-40 (mg/dm³)',
        _fmt(analise.s2040)
      ],
    ]);
  }

  static pw.Widget _buildMacronutrientes(AnaliseSolo analise) {
    return _tabela([
      [
        'Potássio (cmolc/dm³)',
        _fmt(analise.k),
        'Cálcio (cmolc/dm³)',
        _fmt(analise.ca),
      ],
      [
        'Magnésio (cmolc/dm³)',
        _fmt(analise.mg),
        'Alumínio (cmolc/dm³)',
        _fmt(analise.al),
      ],
      [
        'H+Al (cmolc/dm³)',
        _fmt(analise.hMaisAl),
        'Sódio (cmolc/dm³)',
        _fmt(analise.na),
      ],
    ]);
  }

  static pw.Widget _buildBasesECtc(
    AnaliseSolo analise,
    Map<String, double> derivados,
  ) {
    return _tabela([
      [
        'SB (cmolc/dm³)',
        _fmt(_labOrDerived(analise.sb, derivados['sb'])),
        'CTC(T) (cmolc/dm³)',
        _fmt(_labOrDerived(analise.ctc, derivados['ctcTotal'])),
      ],
      [
        'CTC(e) (cmolc/dm³)',
        _fmt(_labOrDerived(analise.ctcEfetiva, derivados['ctcEfetiva'])),
        'V% (%)',
        _fmtPercent(_labOrDerived(analise.vPercent, derivados['vPct'])),
      ],
      [
        'm% (%)',
        _fmtPercent(_labOrDerived(analise.mPercent, derivados['mPct'])),
        '',
        '',
      ],
    ]);
  }

  static pw.Widget _buildSaturacaoBases(Map<String, double> derivados) {
    return _tabela([
      [
        'Ca/T (%)',
        _fmtPercent(derivados['caPctT']),
        'Mg/T (%)',
        _fmtPercent(derivados['mgPctT'])
      ],
      [
        'K/T (%)',
        _fmtPercent(derivados['kPctT']),
        'H+Al/T (%)',
        _fmtPercent(derivados['hAlPctT'])
      ],
    ]);
  }

  static pw.Widget _buildRelacoesBases(Map<String, double> derivados) {
    return _tabela([
      [
        'Ca/Mg',
        _fmtRatio(derivados['relCaMg']),
        'Ca/K',
        _fmtRatio(derivados['relCaK'])
      ],
      [
        'Mg/K',
        _fmtRatio(derivados['relMgK']),
        '(Ca+Mg)/T (%)',
        _fmtPercent(derivados['relCaMgT']),
      ],
    ]);
  }

  static pw.Widget _buildMicronutrientes(AnaliseSolo analise) {
    return _tabela([
      ['Boro', _fmt(analise.b), 'Cobre', _fmt(analise.cu)],
      ['Ferro', _fmt(analise.fe), 'Manganês', _fmt(analise.mn)],
      ['Zinco', _fmt(analise.zn), 'Níquel', _fmt(analise.ni)],
      ['Molibdênio', _fmt(analise.mo), 'Selênio', _fmt(analise.se)],
    ]);
  }

  static pw.Widget _tabela(List<List<String>> linhas) {
    return pw.Table(
      columnWidths: {
        0: const pw.FlexColumnWidth(1.2),
        1: const pw.FlexColumnWidth(1.8),
        2: const pw.FlexColumnWidth(1.2),
        3: const pw.FlexColumnWidth(1.8),
      },
      children: linhas.map((row) {
        return pw.TableRow(
          children: [
            _celulaLabel(row[0]),
            _celulaValor(row[1]),
            _celulaLabel(row.length > 2 ? row[2] : ''),
            _celulaValor(row.length > 3 ? row[3] : ''),
          ],
        );
      }).toList(),
    );
  }

  static pw.Widget _celulaLabel(String text) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.grey700,
          ),
        ),
      );

  static pw.Widget _celulaValor(String text) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: pw.Text(text, style: const pw.TextStyle(fontSize: 9)),
      );

  static String _texto(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Não informado';
    return trimmed;
  }

  static String _fmt(num? value) =>
      _display(AnaliseNumberFormatter.formatDecimal(value));

  static String _fmtPercent(num? value) =>
      _display(AnaliseNumberFormatter.formatDecimal(value, decimals: 0));

  static String _fmtRatio(num? value) =>
      _display(AnaliseNumberFormatter.formatDecimal(value, decimals: 1));

  static String _display(String formatted) =>
      formatted == '-' ? 'Não informado' : formatted;

  static double? _labOrDerived(num? labValue, num? derivedValue) =>
      labValue?.toDouble() ?? derivedValue?.toDouble();
}
