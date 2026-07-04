/// Renders a [ReportDocument] to PDF bytes (plan section 7.12, "Report
/// formats": ".pdf for stable formatted reports").
///
/// Built on the pure-Dart `pdf` package (not `printing`, which is
/// Flutter/platform-dependent and only used later to actually share/print
/// the resulting bytes), so this stays unit-testable without a widget
/// tree. Consumes the same [ReportDocument] tree as
/// [MarkdownReportRenderer] — see that file's header comment for why.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../entities/report_document.dart';

class PdfReportRenderer {
  const PdfReportRenderer();

  Future<Uint8List> render(ReportDocument document) async {
    final pw.Document doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => <pw.Widget>[
          pw.Header(level: 0, text: document.title),
          if (document.subtitle != null)
            pw.Text(document.subtitle!, style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
          pw.SizedBox(height: 4),
          pw.Text(
            'Generated: ${_formatDateTime(document.generatedAt)}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          for (final ReportSection section in document.sections) ..._buildSection(section, level: 1),
        ],
      ),
    );

    return doc.save();
  }

  List<pw.Widget> _buildSection(ReportSection section, {required int level}) {
    if (section.isEmpty) {
      return const <pw.Widget>[];
    }

    final List<pw.Widget> widgets = <pw.Widget>[
      pw.SizedBox(height: 10),
      pw.Header(level: level.clamp(1, 5), text: section.title),
    ];

    for (final ReportField field in section.fields) {
      widgets.add(pw.Bullet(text: '${field.label}: ${field.value}'));
    }
    for (final String paragraph in section.paragraphs) {
      widgets.add(pw.Paragraph(text: paragraph));
    }
    for (final String bullet in section.bullets) {
      widgets.add(pw.Bullet(text: bullet));
    }
    for (final String path in section.imagePaths) {
      try {
        final File file = File(path);
        if (file.existsSync()) {
          final Uint8List imageBytes = file.readAsBytesSync();
          final pw.MemoryImage memoryImage = pw.MemoryImage(imageBytes);
          widgets.add(
            pw.Container(
              alignment: pw.Alignment.centerLeft,
              height: 150,
              margin: const pw.EdgeInsets.symmetric(vertical: 4),
              child: pw.Image(memoryImage, fit: pw.BoxFit.contain),
            ),
          );
        }
      } catch (e) {
        widgets.add(pw.Text('Error loading attachment image: $e'));
      }
    }
    for (final ReportSection subsection in section.subsections) {
      widgets.addAll(_buildSection(subsection, level: level + 1));
    }

    return widgets;
  }

  String _formatDateTime(DateTime dateTime) {
    final DateTime local = dateTime.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} ${two(local.hour)}:${two(local.minute)}';
  }
}
