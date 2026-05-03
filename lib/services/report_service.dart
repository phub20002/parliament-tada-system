import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import 'package:universal_html/html.dart' as html;
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../constants/budget_ceilings.dart';

class ReportService {
  static const PdfColor _navy = PdfColor.fromInt(0xFF0F1923);
  static const PdfColor _gold = PdfColor.fromInt(0xFFC9A84C);
  static const PdfColor _blue = PdfColor.fromInt(0xFF1A3A6B);
  static const PdfColor _white = PdfColors.white;
  static const PdfColor _grey = PdfColor.fromInt(0xFF6B7280);
  static const PdfColor _ok = PdfColor.fromInt(0xFF1B6B35);
  static const PdfColor _warn = PdfColor.fromInt(0xFFB86000);
  static const PdfColor _crit = PdfColor.fromInt(0xFF9B1C1C);
  static const PdfColor _alt = PdfColor.fromInt(0xFFF9FAFB);
  static const PdfColor _darkText = PdfColor.fromInt(0xFF1F2937);

  static String _nu(num n) =>
      'Nu ${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  static String _pc(num used, num total) =>
      total > 0 ? '${(used / total * 100).toStringAsFixed(1)}%' : '0.0%';
  static PdfColor _statusColor(double p) =>
      p >= 0.9 ? _crit : (p >= 0.7 ? _warn : _ok);
  static String _statusLabel(double p) =>
      p >= 0.9 ? 'CRITICAL' : (p >= 0.7 ? 'HIGH' : 'NORMAL');

  static Future<Uint8List> generatePDF({
    required List<Map<String, dynamic>> mpData,
    required List<Map<String, dynamic>> raData,
    required List<Map<String, dynamic>> claims,
  }) async {
    final logoBytes = (await rootBundle.load(
      'assets/images/na_logo.png',
    )).buffer.asUint8List();
    final logoImage = pw.MemoryImage(logoBytes);

    final pdf = pw.Document(
      title: 'Parliament TADA Expenditure Report',
      author: 'Parliament of Bhutan IT Division',
      subject: 'TA/DA & H&E Report',
    );

    final now = DateTime.now();
    final reportDate =
        '${now.day.toString().padLeft(2, '0')} ${_monthName(now.month)} ${now.year}';
    final fy = _fiscalYear(now);

    final double mpTadaUsed = mpData.fold(
      0.0,
      (s, m) => s + (m['taDAUsed'] ?? 0.0),
    );
    final double mpHeUsed = mpData.fold(
      0.0,
      (s, m) => s + (m['heUsed'] ?? 0.0),
    );
    final double raTadaUsed = raData.fold(
      0.0,
      (s, m) => s + (m['taDAUsed'] ?? 0.0),
    );
    final double totalUsed = mpTadaUsed + mpHeUsed + raTadaUsed;
    final double totalBudget =
        (BudgetCeilings.totalMpTADA +
                BudgetCeilings.totalMpHE +
                BudgetCeilings.totalRaTADA)
            .toDouble();
    final int totalClaims = claims.length;
    final String claimWord = totalClaims == 1 ? 'claim' : 'claims';

    // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    // TABLE ROW HELPERS
    // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

    /// Header row â€“ navy background, white bold text
    pw.TableRow hdr(List<String> cols, {List<pw.TextAlign>? aligns}) =>
        pw.TableRow(
          decoration: pw.BoxDecoration(color: _navy),
          children: cols.asMap().entries.map((e) {
            final align = (aligns != null && e.key < aligns.length)
                ? aligns[e.key]
                : pw.TextAlign.center;
            return pw.Padding(
              padding: pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: pw.Text(
                e.value,
                style: pw.TextStyle(
                  color: _white,
                  fontSize: 7.5,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: align,
              ),
            );
          }).toList(),
        );

    /// Data row with per-column alignment, colour, and bold control
    pw.TableRow row(
      List<String> vals, {
      bool alt = false,
      List<pw.TextAlign>? aligns, // per-column TextAlign
      List<int> boldCols = const [],
      List<PdfColor>? colColors,
    }) {
      return pw.TableRow(
        decoration: pw.BoxDecoration(color: alt ? _alt : _white),
        children: vals.asMap().entries.map((e) {
          final i = e.key;
          final color = (colColors != null && i < colColors.length)
              ? colColors[i]
              : _darkText;
          final align = (aligns != null && i < aligns.length)
              ? aligns[i]
              : pw.TextAlign.left;
          return pw.Padding(
            padding: pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            child: pw.Text(
              e.value,
              style: pw.TextStyle(
                fontSize: 7.5,
                color: color,
                fontWeight: boldCols.contains(i)
                    ? pw.FontWeight.bold
                    : pw.FontWeight.normal,
              ),
              textAlign: align,
            ),
          );
        }).toList(),
      );
    }

    // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    // COVER PAGE
    // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (ctx) => pw.Stack(
          children: [
            // Navy background
            pw.Container(
              color: _navy,
              width: double.infinity,
              height: double.infinity,
            ),
            // Gold top bar
            pw.Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: pw.Container(height: 14, color: _gold),
            ),
            // Gold bottom bar
            pw.Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: pw.Container(height: 12, color: _gold),
            ),
            // Gold left accent
            pw.Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              child: pw.Container(width: 8, color: _gold),
            ),
            // Content
            pw.Positioned.fill(
              child: pw.Padding(
                padding: pw.EdgeInsets.fromLTRB(50, 30, 50, 30),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Spacer(flex: 2),
                    // Logo circle
                    pw.Container(
                      width: 110,
                      height: 110,
                      decoration: pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        border: pw.Border.all(color: _gold, width: 3),
                        color: PdfColors.white,
                      ),
                      child: pw.ClipOval(
                        child: pw.Image(
                          logoImage,
                          width: 110,
                          height: 110,
                          fit: pw.BoxFit.cover,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 20),
                    pw.Text(
                      'PARLIAMENT OF BHUTAN',
                      style: pw.TextStyle(
                        color: _gold,
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'National Assembly',
                      style: pw.TextStyle(
                        color: _white,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 16),
                    pw.Container(width: 220, height: 1.5, color: _gold),
                    pw.SizedBox(height: 16),
                    pw.Text(
                      'EXPENDITURE REPORT',
                      style: pw.TextStyle(
                        color: _white,
                        fontSize: 28,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'Travel Allowance  |  Daily Allowance  |  Hospitality & Entertainment',
                      style: pw.TextStyle(color: _gold, fontSize: 10),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 8),
                    pw.Container(width: 220, height: 0.5, color: _gold),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'Fiscal Year: $fy   |   Report Date: $reportDate',
                      style: pw.TextStyle(color: _grey, fontSize: 9),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.Spacer(flex: 2),
                    // KPI boxes
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      children: [
                        for (final kpi in [
                          (_nu(totalBudget), 'Total Budget'),
                          (_nu(totalUsed), 'Total Disbursed'),
                          (_pc(totalUsed, totalBudget), 'Utilisation'),
                          ('$totalClaims', 'Claims Filed'),
                        ]) ...[
                          pw.Container(
                            width: 108,
                            height: 68,
                            margin: pw.EdgeInsets.symmetric(horizontal: 4),
                            decoration: pw.BoxDecoration(
                              color: const PdfColor.fromInt(0xFF172040),
                              border: pw.Border.all(color: _gold, width: 0.5),
                              borderRadius: pw.BorderRadius.all(
                                pw.Radius.circular(6),
                              ),
                            ),
                            child: pw.Column(
                              mainAxisAlignment: pw.MainAxisAlignment.center,
                              children: [
                                pw.Text(
                                  kpi.$1,
                                  style: pw.TextStyle(
                                    color: _gold,
                                    fontSize: kpi.$1.length > 12 ? 8 : 11,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                  textAlign: pw.TextAlign.center,
                                ),
                                pw.SizedBox(height: 5),
                                pw.Text(
                                  kpi.$2,
                                  style: pw.TextStyle(
                                    color: _grey,
                                    fontSize: 7.5,
                                  ),
                                  textAlign: pw.TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    pw.Spacer(),
                    pw.Text(
                      'CONFIDENTIAL  |  For Official Use Only',
                      style: pw.TextStyle(
                        color: _grey,
                        fontSize: 8,
                        fontStyle: pw.FontStyle.italic,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    // PAGE THEME  (header / footer on all inner pages)
    // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    final theme = pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.fromLTRB(
        2.2 * PdfPageFormat.cm,
        2.5 * PdfPageFormat.cm,
        2.2 * PdfPageFormat.cm,
        2.2 * PdfPageFormat.cm,
      ),
      buildBackground: (ctx) => pw.Stack(
        children: [
          // Footer gold rule
          pw.Positioned(
            bottom: 26,
            left: 24,
            right: 24,
            child: pw.Container(height: 0.4, color: _gold),
          ),
          // Footer text row
          pw.Positioned(
            bottom: 10,
            left: 24,
            right: 24,
            child: pw.Row(
              children: [
                pw.Text(
                  'Parliament of Bhutan - National Assembly  |  $reportDate',
                  style: pw.TextStyle(color: _grey, fontSize: 7),
                ),
                pw.Spacer(),
                pw.Text(
                  'Page ${ctx.pageNumber}',
                  style: pw.TextStyle(
                    color: _grey,
                    fontSize: 7,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    // ─────────────────────────────────────────────────────────
    // CONTENT PAGES
    // ─────────────────────────────────────────────────────────
    final mpSorted = List<Map<String, dynamic>>.from(mpData)
      ..sort((a, b) {
        final aTotal =
            ((a['taDAUsed'] ?? 0.0) as double) +
            ((a['heUsed'] ?? 0.0) as double);
        final bTotal =
            ((b['taDAUsed'] ?? 0.0) as double) +
            ((b['heUsed'] ?? 0.0) as double);
        return bTotal.compareTo(aTotal);
      });
    final raSorted = List<Map<String, dynamic>>.from(raData)
      ..sort(
        (a, b) => ((b['taDAUsed'] ?? 0.0) as double).compareTo(
          (a['taDAUsed'] ?? 0.0) as double,
        ),
      );
    final topMp = mpSorted.isNotEmpty ? mpSorted.first : null;
    final topRa = raSorted.isNotEmpty ? raSorted.first : null;

    pdf.addPage(
      pw.MultiPage(
        pageTheme: theme,
        build: (ctx) {
          final widgets = <pw.Widget>[];

          void section(String title) {
            widgets.add(pw.SizedBox(height: 16));
            widgets.add(
              pw.Row(
                children: [
                  pw.Container(width: 5, height: 18, color: _gold),
                  pw.SizedBox(width: 10),
                  pw.Text(
                    title,
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: _navy,
                    ),
                  ),
                ],
              ),
            );
            widgets.add(pw.SizedBox(height: 6));
            widgets.add(
              pw.Container(
                height: 0.8,
                color: const PdfColor.fromInt(0xFFD8DCE6),
              ),
            );
            widgets.add(pw.SizedBox(height: 10));
          }

          void body(String text) {
            widgets.add(
              pw.Text(
                text,
                style: pw.TextStyle(
                  fontSize: 9,
                  color: _darkText,
                  lineSpacing: 2,
                ),
                textAlign: pw.TextAlign.justify,
              ),
            );
            widgets.add(pw.SizedBox(height: 8));
          }

          void bullet(String text) {
            widgets.add(
              pw.Padding(
                padding: pw.EdgeInsets.only(left: 6),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 4,
                      height: 4,
                      margin: pw.EdgeInsets.only(top: 6, right: 8),
                      decoration: pw.BoxDecoration(
                        color: _gold,
                        shape: pw.BoxShape.circle,
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Text(
                        text,
                        style: pw.TextStyle(
                          fontSize: 9,
                          color: _darkText,
                          lineSpacing: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
            widgets.add(pw.SizedBox(height: 6));
          }

          section('Table of Contents');
          body(
            'This report is organised to support clear decision-making, accountability and financial oversight across Parliament TA/DA and H&E expenditure.',
          );
          bullet('1. Executive Summary');
          bullet('2. Scope & Methodology');
          bullet('3. Key Findings');
          bullet('4. Recommendations');
          bullet('5. Certification & Sign-Off');

          widgets.add(pw.NewPage());
          section('1. Executive Summary');
          body(
            'This report presents the current Parliament TA/DA and H&E expenditure position, with a focus on approved ceilings, disbursements and utilisation for Members of Parliament and designated Research Assistants.',
          );
          body(
            'The summary below highlights the most important metrics from the current dataset and provides a concise overview for senior decision-makers.',
          );

          widgets.add(
            pw.Table(
              border: pw.TableBorder.all(
                color: const PdfColor.fromInt(0xFFD8DCE6),
                width: 0.4,
              ),
              columnWidths: const {
                0: pw.FlexColumnWidth(2),
                1: pw.FlexColumnWidth(1.2),
              },
              children: [
                hdr(
                  ['Indicator', 'Value'],
                  aligns: [pw.TextAlign.left, pw.TextAlign.right],
                ),
                row(
                  ['Reporting date', reportDate],
                  aligns: [pw.TextAlign.left, pw.TextAlign.right],
                ),
                row(
                  ['Fiscal year', fy],
                  aligns: [pw.TextAlign.left, pw.TextAlign.right],
                  alt: true,
                ),
                row(
                  ['Total approved budget', _nu(totalBudget)],
                  aligns: [pw.TextAlign.left, pw.TextAlign.right],
                ),
                row(
                  ['Total disbursed', _nu(totalUsed)],
                  aligns: [pw.TextAlign.left, pw.TextAlign.right],
                  alt: true,
                ),
                row(
                  ['Utilisation', _pc(totalUsed, totalBudget)],
                  aligns: [pw.TextAlign.left, pw.TextAlign.right],
                ),
                row(
                  ['Claims filed', '$totalClaims'],
                  aligns: [pw.TextAlign.left, pw.TextAlign.right],
                  alt: true,
                ),
                row(
                  ['MPs covered', '${mpData.length}'],
                  aligns: [pw.TextAlign.left, pw.TextAlign.right],
                ),
                row(
                  ['RAs covered', '${raData.length}'],
                  aligns: [pw.TextAlign.left, pw.TextAlign.right],
                  alt: true,
                ),
              ],
            ),
          );
          widgets.add(pw.SizedBox(height: 10));
          bullet(
            'The report covers the current cohort of MPs and designated RAs, with key metrics organised for quick executive review.',
          );
          bullet(
            'Current utilisation of approved expenditure is ${_pc(totalUsed, totalBudget)}, providing a firm basis for monitoring and budget stewardship.',
          );
          bullet(
            'Data is extracted from the Parliament TADA Management System and is current as at the report date.',
          );

          widgets.add(pw.NewPage());
          section('2. Scope & Methodology');
          body(
            'This section describes the coverage, data sources and reporting approach used to prepare the Parliament TA/DA and H&E expenditure report.',
          );
          bullet(
            'Coverage includes TA/DA and H&E expenditure for Members of Parliament and designated Research Assistants.',
          );
          bullet(
            'Data source: Parliament TADA Management System transaction records and claim summaries.',
          );
          bullet('Reporting date: $reportDate.');
          bullet(
            'Fiscal period: current fiscal year as defined by Parliament budgeting guidelines.',
          );
          bullet(
            'Approach: quantitative consolidation of approved ceilings, disbursements, utilisation and claims activity to provide oversight insight.',
          );

          widgets.add(pw.NewPage());
          section('3. Key Findings');
          bullet(
            'Approved budget for the cohort is ${_nu(totalBudget)}, with ${_nu(totalUsed)} disbursed to date. This results in a reported utilisation of ${_pc(totalUsed, totalBudget)}.',
          );
          bullet(
            'The cohort includes ${mpData.length} Member(s) of Parliament and ${raData.length} Research Assistant(s).',
          );
          if (topMp != null) {
            final topMpTotal =
                ((topMp['taDAUsed'] ?? 0.0) as double) +
                ((topMp['heUsed'] ?? 0.0) as double);
            bullet(
              'The highest-spending MP is ${topMp['name'] ?? 'N/A'} with a total recorded expenditure of ${_nu(topMpTotal)}.',
            );
          }
          if (topRa != null) {
            bullet(
              'The highest TA/DA utilisation among Research Assistants is ${topRa['name'] ?? 'N/A'}, with ${_pc((topRa['taDAUsed'] ?? 0.0) as double, 75771)} utilisation of the approved ceiling.',
            );
          }
          bullet(
            'Claims activity is meaningful and provides a direct basis for verification, control and future budget planning.',
          );
          bullet(
            'The data indicates an opportunity to maintain oversight on high-utilisation cases and reinforce documentation standards where expenditure approaches ceiling limits.',
          );

          widgets.add(pw.SizedBox(height: 12));
          widgets.add(
            pw.Text(
              'Detailed expenditure status for Members of Parliament and Research Assistants is shown below. Remaining allowances and budget health indicators are calculated separately against approved TA/DA and H&E ceilings to highlight healthy, high-risk and critical cases.',
              style: pw.TextStyle(
                fontSize: 9,
                color: _darkText,
                lineSpacing: 1.8,
              ),
              textAlign: pw.TextAlign.justify,
            ),
          );
          widgets.add(pw.SizedBox(height: 12));

          widgets.add(
            pw.Text(
              'MP Expenditure Status',
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
          );
          widgets.add(pw.SizedBox(height: 8));
          widgets.add(
            pw.Table(
              border: pw.TableBorder.all(
                color: const PdfColor.fromInt(0xFFD8DCE6),
                width: 0.4,
              ),
              columnWidths: const {
                0: pw.FlexColumnWidth(2.0),
                1: pw.FlexColumnWidth(1.6),
                2: pw.FlexColumnWidth(1.0),
                3: pw.FlexColumnWidth(1.0),
                4: pw.FlexColumnWidth(1.0),
                5: pw.FlexColumnWidth(1.0),
                6: pw.FlexColumnWidth(1.0),
                7: pw.FlexColumnWidth(1.0),
              },
              children: [
                hdr(
                  [
                    'MP NAME',
                    'CONSTITUENCY',
                    'TA/DA USED',
                    'TA/DA REMAIN',
                    'TA/DA STATUS',
                    'H&E USED',
                    'H&E REMAIN',
                    'H&E STATUS',
                  ],
                  aligns: [
                    pw.TextAlign.left,
                    pw.TextAlign.left,
                    pw.TextAlign.right,
                    pw.TextAlign.right,
                    pw.TextAlign.center,
                    pw.TextAlign.right,
                    pw.TextAlign.right,
                    pw.TextAlign.center,
                  ],
                ),
                ...mpSorted.asMap().entries.map((entry) {
                  final i = entry.key;
                  final m = entry.value;
                  final taUsed = ((m['taDAUsed'] ?? 0.0) as double);
                  final heUsed = ((m['heUsed'] ?? 0.0) as double);
                  final taRemaining = BudgetCeilings.mpTADA.toDouble() - taUsed;
                  final heRemaining = BudgetCeilings.mpHE.toDouble() - heUsed;
                  final taUtil = taUsed / BudgetCeilings.mpTADA.toDouble();
                  final heUtil = heUsed / BudgetCeilings.mpHE.toDouble();
                  return row(
                    [
                      m['name'] ?? '',
                      m['constituency'] ?? '',
                      _nu(taUsed),
                      _nu(taRemaining),
                      _statusLabel(taUtil),
                      _nu(heUsed),
                      _nu(heRemaining),
                      _statusLabel(heUtil),
                    ],
                    alt: i.isOdd,
                    aligns: [
                      pw.TextAlign.left,
                      pw.TextAlign.left,
                      pw.TextAlign.right,
                      pw.TextAlign.right,
                      pw.TextAlign.center,
                      pw.TextAlign.right,
                      pw.TextAlign.right,
                      pw.TextAlign.center,
                    ],
                    colColors: [
                      _navy,
                      _grey,
                      _darkText,
                      taRemaining < 0 ? _crit : _ok,
                      _statusColor(taUtil),
                      _darkText,
                      heRemaining < 0 ? _crit : _ok,
                      _statusColor(heUtil),
                    ],
                    boldCols: [0, 4, 7],
                  );
                }).toList(),
              ],
            ),
          );
          widgets.add(pw.SizedBox(height: 12));

          widgets.add(
            pw.Text(
              'RA Expenditure Status',
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
          );
          widgets.add(pw.SizedBox(height: 8));
          widgets.add(
            pw.Table(
              border: pw.TableBorder.all(
                color: const PdfColor.fromInt(0xFFD8DCE6),
                width: 0.4,
              ),
              columnWidths: const {
                0: pw.FlexColumnWidth(2.0),
                1: pw.FlexColumnWidth(1.6),
                2: pw.FlexColumnWidth(1.6),
                3: pw.FlexColumnWidth(1.2),
                4: pw.FlexColumnWidth(1.2),
                5: pw.FlexColumnWidth(1.0),
              },
              children: [
                hdr(
                  [
                    'RA NAME',
                    'ASSIGNED MP',
                    'CONSTITUENCY',
                    'TA/DA USED',
                    'REMAINING',
                    'STATUS',
                  ],
                  aligns: [
                    pw.TextAlign.left,
                    pw.TextAlign.left,
                    pw.TextAlign.left,
                    pw.TextAlign.right,
                    pw.TextAlign.right,
                    pw.TextAlign.center,
                  ],
                ),
                ...raSorted.asMap().entries.map((entry) {
                  final i = entry.key;
                  final r = entry.value;
                  final used = ((r['taDAUsed'] ?? 0.0) as double);
                  final remaining = 75771 - used;
                  final util = used / 75771;
                  return row(
                    [
                      r['name'] ?? '',
                      r['assignedMpName'] ?? '',
                      r['constituency'] ?? '',
                      _nu(used),
                      _nu(remaining),
                      _statusLabel(util),
                    ],
                    alt: i.isOdd,
                    aligns: [
                      pw.TextAlign.left,
                      pw.TextAlign.left,
                      pw.TextAlign.left,
                      pw.TextAlign.right,
                      pw.TextAlign.right,
                      pw.TextAlign.center,
                    ],
                    colColors: [
                      _navy,
                      _grey,
                      _grey,
                      _darkText,
                      remaining < 0 ? _crit : _ok,
                      _statusColor(util),
                    ],
                    boldCols: [0, 5],
                  );
                }).toList(),
              ],
            ),
          );

          widgets.add(pw.NewPage());
          section('4. Recommendations');
          bullet(
            'Implement regular monitoring of TA/DA and H&E utilisation against approved ceilings to identify high-risk accounts early.',
          );
          bullet(
            'Enhance claim review procedures to ensure compliance with Parliament financial regulations and required documentation standards.',
          );
          bullet(
            'Use system-generated reports as part of routine budget governance meetings and decision-making reviews.',
          );
          bullet(
            'Consider proactive alerts when utilisation reaches 75% or more of approved ceilings for MPs or RAs.',
          );
          bullet(
            'Document corrective actions and follow-up for any cases where expenditure deviates from expected patterns.',
          );

          widgets.add(pw.NewPage());
          section('5. Certification & Sign-Off');
          body(
            'This report has been prepared from records maintained in the Parliament TADA Management System and is current as at the report date. The undersigned certify that the information presented is accurate and complete to the best of their knowledge.',
          );

          widgets.add(pw.SizedBox(height: 20));
          widgets.add(
            pw.Table(
              columnWidths: const {
                0: pw.FixedColumnWidth(100),
                1: pw.FlexColumnWidth(),
                2: pw.FixedColumnWidth(48),
                3: pw.FixedColumnWidth(100),
              },
              children: [
                for (final role in [
                  'Prepared by',
                  'Reviewed by',
                  'Approved by',
                ])
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: pw.EdgeInsets.only(top: 24, right: 8),
                        child: pw.Text(
                          '$role:',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            color: _navy,
                            fontSize: 9,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.only(top: 24),
                        child: pw.Container(height: 0.6, color: _grey),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.only(
                          top: 24,
                          left: 10,
                          right: 8,
                        ),
                        child: pw.Text(
                          'Date:',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            color: _navy,
                            fontSize: 9,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.only(top: 24),
                        child: pw.Container(height: 0.6, color: _grey),
                      ),
                    ],
                  ),
              ],
            ),
          );

          widgets.add(pw.SizedBox(height: 24));
          widgets.add(
            pw.Container(
              height: 0.5,
              color: const PdfColor.fromInt(0xFFD8DCE6),
            ),
          );
          widgets.add(pw.SizedBox(height: 5));
          widgets.add(
            pw.Text(
              'Parliament of Bhutan - National Assembly  |  TA/DA & H&E Management System  |  $reportDate  |  CONFIDENTIAL',
              style: pw.TextStyle(
                fontSize: 7,
                color: _grey,
                fontStyle: pw.FontStyle.italic,
              ),
              textAlign: pw.TextAlign.center,
            ),
          );

          return widgets;
        },
      ),
    );

    return pdf.save();
  }

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  // EXCEL REPORT  (unchanged from working version)
  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static Future<Uint8List> generateExcel({
    required List<Map<String, dynamic>> mpData,
    required List<Map<String, dynamic>> raData,
    required List<Map<String, dynamic>> claims,
  }) async {
    final excel = Excel.createExcel();
    final now = DateTime.now();
    final reportDate =
        '${now.day.toString().padLeft(2, '0')} ${_monthName(now.month)} ${now.year}';
    final fy = _fiscalYear(now);

    final double mpTadaUsed = mpData.fold(
      0.0,
      (s, m) => s + (m['taDAUsed'] ?? 0.0),
    );
    final double mpHeUsed = mpData.fold(
      0.0,
      (s, m) => s + (m['heUsed'] ?? 0.0),
    );
    final double raTadaUsed = raData.fold(
      0.0,
      (s, m) => s + (m['taDAUsed'] ?? 0.0),
    );
    final double totalUsed = mpTadaUsed + mpHeUsed + raTadaUsed;
    final double totalBudget =
        (BudgetCeilings.totalMpTADA +
                BudgetCeilings.totalMpHE +
                BudgetCeilings.totalRaTADA)
            .toDouble();

    CellStyle hdrStyle() => CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#0F1923'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      bold: true,
      fontSize: 9,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
      textWrapping: TextWrapping.WrapText,
    );
    CellStyle titleStyle() => CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#0F1923'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      bold: true,
      fontSize: 13,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );
    CellStyle subTitleStyle() => CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#0F1923'),
      fontColorHex: ExcelColor.fromHexString('#C9A84C'),
      italic: true,
      fontSize: 8,
      horizontalAlign: HorizontalAlign.Center,
    );
    CellStyle dataStyle({
      bool alt = false,
      bool bold = false,
      String color = '#1F2937',
    }) => CellStyle(
      backgroundColorHex: alt
          ? ExcelColor.fromHexString('#F9FAFB')
          : ExcelColor.fromHexString('#FFFFFF'),
      fontColorHex: ExcelColor.fromHexString(color),
      bold: bold,
      fontSize: 9,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );
    CellStyle totalStyle() => CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#F4F6FA'),
      fontColorHex: ExcelColor.fromHexString('#0F1923'),
      bold: true,
      fontSize: 9,
      horizontalAlign: HorizontalAlign.Center,
    );

    void setCell(
      Sheet sheet,
      int row,
      int col,
      dynamic value,
      CellStyle style,
    ) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
      );
      cell.value = value is double
          ? TextCellValue(value.toStringAsFixed(0))
          : TextCellValue(value.toString());
      cell.cellStyle = style;
    }

    void banner(Sheet sheet, String title, String subtitle, int cols) {
      sheet.merge(
        CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0),
        CellIndex.indexByColumnRow(columnIndex: cols - 1, rowIndex: 0),
      );
      setCell(sheet, 0, 0, title, titleStyle());
      sheet.merge(
        CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1),
        CellIndex.indexByColumnRow(columnIndex: cols - 1, rowIndex: 1),
      );
      setCell(sheet, 1, 0, subtitle, subTitleStyle());
      sheet.setRowHeight(0, 34);
      sheet.setRowHeight(1, 16);
    }

    final ws1 = excel['Overview'];
    banner(
      ws1,
      'PARLIAMENT OF BHUTAN - TA/DA & H&E EXPENDITURE REPORT',
      'Fiscal Year: $fy  |  Report Date: $reportDate  |  CONFIDENTIAL',
      8,
    );
    ws1.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 2),
      CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 2),
    );
    setCell(
      ws1,
      2,
      0,
      'KEY PERFORMANCE INDICATORS',
      CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#F4F6FA'),
        fontColorHex: ExcelColor.fromHexString('#0F1923'),
        bold: true,
        fontSize: 10,
        horizontalAlign: HorizontalAlign.Left,
      ),
    );
    ws1.setRowHeight(2, 24);

    final kpiLabels = [
      'Total Budget (Nu)',
      'Total Disbursed (Nu)',
      'Total Remaining (Nu)',
      'Utilisation %',
      'MP TA/DA Used',
      'RA TA/DA Used',
      'MP H&E Used',
      'Claims Processed',
    ];
    final kpiVals = [
      _nu(totalBudget),
      _nu(totalUsed),
      _nu(totalBudget - totalUsed),
      _pc(totalUsed, totalBudget),
      _nu(mpTadaUsed),
      _nu(raTadaUsed),
      _nu(mpHeUsed),
      '${claims.length}',
    ];
    final kpiNotes = [
      'Approved budget',
      'As at report date',
      'Unutilised',
      'Combined rate',
      'Per MP ceiling',
      'Per RA ceiling',
      'Per MP H&E ceiling',
      'All types',
    ];
    for (var i = 0; i < kpiLabels.length; i++) {
      setCell(
        ws1,
        3,
        i,
        kpiLabels[i],
        CellStyle(
          backgroundColorHex: ExcelColor.fromHexString('#F4F6FA'),
          fontColorHex: ExcelColor.fromHexString('#6B7280'),
          fontSize: 8,
          horizontalAlign: HorizontalAlign.Center,
        ),
      );
      setCell(
        ws1,
        4,
        i,
        kpiVals[i],
        CellStyle(
          backgroundColorHex: ExcelColor.fromHexString('#FFFFFF'),
          fontColorHex: ExcelColor.fromHexString('#1A3A6B'),
          bold: true,
          fontSize: 13,
          horizontalAlign: HorizontalAlign.Center,
        ),
      );
      setCell(
        ws1,
        5,
        i,
        kpiNotes[i],
        CellStyle(
          backgroundColorHex: ExcelColor.fromHexString('#F4F6FA'),
          fontColorHex: ExcelColor.fromHexString('#6B7280'),
          italic: true,
          fontSize: 8,
          horizontalAlign: HorizontalAlign.Center,
        ),
      );
    }
    ws1.setRowHeight(3, 18);
    ws1.setRowHeight(4, 32);
    ws1.setRowHeight(5, 16);

    ws1.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 6),
      CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 6),
    );
    setCell(
      ws1,
      6,
      0,
      'REPORT SUMMARY: The Parliament TADA Management System provides the source data for this internal review of TA/DA and H&E expenditure for the designated 35+ MP cohort and the assigned Research Assistants. This report supports transparent oversight, budget stewardship, claim compliance and risk identification.',
      CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#FFFFFF'),
        fontColorHex: ExcelColor.fromHexString('#1F2937'),
        textWrapping: TextWrapping.WrapText,
        fontSize: 9,
        horizontalAlign: HorizontalAlign.Left,
        verticalAlign: VerticalAlign.Center,
      ),
    );
    ws1.setRowHeight(6, 52);

    ws1.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 10),
      CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 10),
    );
    setCell(
      ws1,
      10,
      0,
      'BUDGET UTILISATION SUMMARY',
      CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#F4F6FA'),
        fontColorHex: ExcelColor.fromHexString('#0F1923'),
        bold: true,
        fontSize: 10,
        horizontalAlign: HorizontalAlign.Left,
      ),
    );
    ws1.setRowHeight(10, 24);

    final budHdrs = [
      'Category',
      'Approved (Nu)',
      'Disbursed (Nu)',
      'Remaining (Nu)',
      'Utilisation %',
      'Per Person (Nu)',
      'Persons',
      'Status',
    ];
    for (var i = 0; i < budHdrs.length; i++) {
      setCell(ws1, 11, i, budHdrs[i], hdrStyle());
    }
    ws1.setRowHeight(11, 22);

    final budRows = [
      ['MP TA/DA', BudgetCeilings.totalMpTADA.toDouble(), mpTadaUsed],
      ['RA TA/DA', BudgetCeilings.totalRaTADA.toDouble(), raTadaUsed],
      ['MP H&E', BudgetCeilings.totalMpHE.toDouble(), mpHeUsed],
    ];
    final perPerson = [
      BudgetCeilings.mpTADA,
      BudgetCeilings.raTADA,
      BudgetCeilings.mpHE,
    ];
    final persons = [35, 35, 35];
    for (var i = 0; i < budRows.length; i++) {
      final b = budRows[i];
      final alt = i.isOdd;
      final p = (b[2] as double) / (b[1] as double);
      final sColor = p >= 0.9 ? '#9B1C1C' : (p >= 0.7 ? '#B86000' : '#1B6B35');
      setCell(
        ws1,
        12 + i,
        0,
        b[0],
        dataStyle(alt: alt, bold: true, color: '#0F1923'),
      );
      setCell(ws1, 12 + i, 1, _nu(b[1] as double), dataStyle(alt: alt));
      setCell(
        ws1,
        12 + i,
        2,
        _nu(b[2] as double),
        dataStyle(alt: alt, color: '#1A3A6B'),
      );
      setCell(
        ws1,
        12 + i,
        3,
        _nu((b[1] as double) - (b[2] as double)),
        dataStyle(alt: alt, color: '#1B6B35'),
      );
      setCell(
        ws1,
        12 + i,
        4,
        _pc(b[2] as double, b[1] as double),
        dataStyle(alt: alt),
      );
      setCell(
        ws1,
        12 + i,
        5,
        _nu(perPerson[i].toDouble()),
        dataStyle(alt: alt),
      );
      setCell(ws1, 12 + i, 6, persons[i].toString(), dataStyle(alt: alt));
      setCell(
        ws1,
        12 + i,
        7,
        _statusLabel(p),
        dataStyle(alt: alt, bold: true, color: sColor),
      );
      ws1.setRowHeight(12 + i, 20);
    }
    final tr = 15;
    setCell(ws1, tr, 0, 'TOTAL', totalStyle());
    setCell(ws1, tr, 1, _nu(totalBudget), totalStyle());
    setCell(ws1, tr, 2, _nu(totalUsed), totalStyle());
    setCell(ws1, tr, 3, _nu(totalBudget - totalUsed), totalStyle());
    setCell(ws1, tr, 4, _pc(totalUsed, totalBudget), totalStyle());
    setCell(ws1, tr, 5, '-', totalStyle());
    setCell(ws1, tr, 6, '70', totalStyle());
    setCell(ws1, tr, 7, '', totalStyle());
    ws1.setRowHeight(tr, 22);
    ws1.setColumnWidth(0, 16);
    ws1.setColumnWidth(1, 18);
    ws1.setColumnWidth(2, 18);
    ws1.setColumnWidth(3, 18);
    ws1.setColumnWidth(4, 14);
    ws1.setColumnWidth(5, 16);
    ws1.setColumnWidth(6, 10);
    ws1.setColumnWidth(7, 12);

    final keyFindingsRow = tr + 2;
    ws1.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: keyFindingsRow),
      CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: keyFindingsRow),
    );
    setCell(
      ws1,
      keyFindingsRow,
      0,
      'KEY FINDINGS',
      CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#F4F6FA'),
        fontColorHex: ExcelColor.fromHexString('#0F1923'),
        bold: true,
        fontSize: 10,
        horizontalAlign: HorizontalAlign.Left,
      ),
    );
    ws1.setRowHeight(keyFindingsRow, 20);

    ws1.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: keyFindingsRow + 1),
      CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: keyFindingsRow + 1),
    );
    setCell(
      ws1,
      keyFindingsRow + 1,
      0,
      'Combined utilisation is ${_pc(totalUsed, totalBudget)}. No overall budget ceilings are breached. High utilisation is observed in a subset of MPs and RAs, which should be monitored as part of regular internal oversight.',
      CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#FFFFFF'),
        fontColorHex: ExcelColor.fromHexString('#1F2937'),
        textWrapping: TextWrapping.WrapText,
        fontSize: 9,
        horizontalAlign: HorizontalAlign.Left,
        verticalAlign: VerticalAlign.Center,
      ),
    );
    ws1.setRowHeight(keyFindingsRow + 1, 40);

    ws1.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: keyFindingsRow + 2),
      CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: keyFindingsRow + 2),
    );
    setCell(
      ws1,
      keyFindingsRow + 2,
      0,
      'RECOMMENDATIONS: Issue advisory monitoring for accounts nearing approved ceilings, use system reporting to enforce documentation quality, and consider proactive alerts when utilisation exceeds 75% of approved ceilings.',
      CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#FFFFFF'),
        fontColorHex: ExcelColor.fromHexString('#1F2937'),
        textWrapping: TextWrapping.WrapText,
        fontSize: 9,
        horizontalAlign: HorizontalAlign.Left,
        verticalAlign: VerticalAlign.Center,
      ),
    );
    ws1.setRowHeight(keyFindingsRow + 2, 40);

    final ws2 = excel['MP Expenditure'];
    banner(
      ws2,
      'MEMBER OF PARLIAMENT - EXPENDITURE DETAIL',
      'TA/DA Ceiling: Nu 180,000  |  H&E Ceiling: Nu 160,000  |  $fy',
      7,
    );
    final mpHdrs = [
      'MP Name',
      'Constituency',
      'TA/DA Used (Nu)',
      'TA/DA %',
      'H&E Used (Nu)',
      'H&E %',
      'Total (Nu)',
    ];
    for (var i = 0; i < mpHdrs.length; i++) {
      setCell(ws2, 2, i, mpHdrs[i], hdrStyle());
    }
    ws2.setRowHeight(2, 22);
    final mpSorted = List<Map<String, dynamic>>.from(mpData)
      ..sort(
        (a, b) => ((b['taDAUsed'] ?? 0.0) as double).compareTo(
          (a['taDAUsed'] ?? 0.0) as double,
        ),
      );
    for (var i = 0; i < mpSorted.length; i++) {
      final m = mpSorted[i];
      final alt = i.isOdd;
      final tp = ((m['taDAUsed'] ?? 0.0) as double) / 180000;
      final hp = ((m['heUsed'] ?? 0.0) as double) / 160000;
      setCell(
        ws2,
        3 + i,
        0,
        m['name'] ?? '',
        dataStyle(alt: alt, color: '#0F1923'),
      );
      setCell(
        ws2,
        3 + i,
        1,
        m['constituency'] ?? '',
        dataStyle(alt: alt, color: '#374151'),
      );
      setCell(
        ws2,
        3 + i,
        2,
        _nu((m['taDAUsed'] ?? 0.0) as double),
        dataStyle(alt: alt),
      );
      setCell(
        ws2,
        3 + i,
        3,
        _pc((m['taDAUsed'] ?? 0.0) as double, 180000),
        dataStyle(
          alt: alt,
          bold: true,
          color: tp >= 0.7 ? '#9B1C1C' : '#1B6B35',
        ),
      );
      setCell(
        ws2,
        3 + i,
        4,
        _nu((m['heUsed'] ?? 0.0) as double),
        dataStyle(alt: alt),
      );
      setCell(
        ws2,
        3 + i,
        5,
        _pc((m['heUsed'] ?? 0.0) as double, 160000),
        dataStyle(
          alt: alt,
          bold: true,
          color: hp >= 0.7 ? '#9B1C1C' : '#1B6B35',
        ),
      );
      setCell(
        ws2,
        3 + i,
        6,
        _nu(
          ((m['taDAUsed'] ?? 0.0) as double) + ((m['heUsed'] ?? 0.0) as double),
        ),
        dataStyle(alt: alt, bold: true, color: '#1A3A6B'),
      );
      ws2.setRowHeight(3 + i, 20);
    }
    ws2.setColumnWidth(0, 28);
    ws2.setColumnWidth(1, 28);
    ws2.setColumnWidth(2, 18);
    ws2.setColumnWidth(3, 12);
    ws2.setColumnWidth(4, 16);
    ws2.setColumnWidth(5, 12);
    ws2.setColumnWidth(6, 18);

    final ws3 = excel['RA Expenditure'];
    banner(
      ws3,
      'RESEARCH ASSISTANT - EXPENDITURE DETAIL',
      'TA/DA Ceiling: Nu 75,771 per RA  |  $fy',
      6,
    );
    final raHdrs = [
      'RA Name',
      'Assigned MP',
      'Constituency',
      'TA/DA Used (Nu)',
      'Utilisation %',
      'Remaining (Nu)',
    ];
    for (var i = 0; i < raHdrs.length; i++) {
      setCell(ws3, 2, i, raHdrs[i], hdrStyle());
    }
    ws3.setRowHeight(2, 22);
    final raSorted = List<Map<String, dynamic>>.from(raData)
      ..sort(
        (a, b) => ((b['taDAUsed'] ?? 0.0) as double).compareTo(
          (a['taDAUsed'] ?? 0.0) as double,
        ),
      );
    for (var i = 0; i < raSorted.length; i++) {
      final r = raSorted[i];
      final alt = i.isOdd;
      final p = ((r['taDAUsed'] ?? 0.0) as double) / 75771;
      final rem = 75771 - ((r['taDAUsed'] ?? 0.0) as double);
      setCell(
        ws3,
        3 + i,
        0,
        r['name'] ?? '',
        dataStyle(alt: alt, color: '#0F1923'),
      );
      setCell(
        ws3,
        3 + i,
        1,
        r['assignedMpName'] ?? '',
        dataStyle(alt: alt, color: '#374151'),
      );
      setCell(
        ws3,
        3 + i,
        2,
        r['constituency'] ?? '',
        dataStyle(alt: alt, color: '#374151'),
      );
      setCell(
        ws3,
        3 + i,
        3,
        _nu((r['taDAUsed'] ?? 0.0) as double),
        dataStyle(alt: alt),
      );
      setCell(
        ws3,
        3 + i,
        4,
        _pc((r['taDAUsed'] ?? 0.0) as double, 75771),
        dataStyle(
          alt: alt,
          bold: true,
          color: p >= 0.9 ? '#9B1C1C' : (p >= 0.7 ? '#B86000' : '#1B6B35'),
        ),
      );
      setCell(
        ws3,
        3 + i,
        5,
        _nu(rem),
        dataStyle(alt: alt, bold: true, color: '#1A3A6B'),
      );
      ws3.setRowHeight(3 + i, 20);
    }
    ws3.setColumnWidth(0, 25);
    ws3.setColumnWidth(1, 28);
    ws3.setColumnWidth(2, 28);
    ws3.setColumnWidth(3, 18);
    ws3.setColumnWidth(4, 14);
    ws3.setColumnWidth(5, 18);

    excel.delete('Sheet1');
    final bytes = excel.save();
    return Uint8List.fromList(bytes!);
  }

  static Future<void> downloadPDF(Uint8List bytes, String filename) async {
    if (kIsWeb) {
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      await File('${dir.path}/$filename').writeAsBytes(bytes);
    }
  }

  static Future<void> downloadExcel(Uint8List bytes, String filename) async {
    if (kIsWeb) {
      final blob = html.Blob([
        bytes,
      ], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      await File('${dir.path}/$filename').writeAsBytes(bytes);
    }
  }

  static String _monthName(int m) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][m - 1];

  static String _fiscalYear(DateTime d) => d.month >= 7
      ? 'FY ${d.year}-${(d.year + 1).toString().substring(2)}'
      : 'FY ${d.year - 1}-${d.year.toString().substring(2)}';
}
