/// Unit tests for [PdfReportRenderer] (plan section 18, "Golden/manual
/// checks for PDF layout" — kept as a functional smoke test since golden
/// PDF-image comparison is out of scope for a headless test run).
library;

import 'dart:typed_data';

import 'package:basirah/features/reports/domain/entities/report_document.dart';
import 'package:basirah/features/reports/domain/rendering/pdf_report_renderer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final PdfReportRenderer renderer = const PdfReportRenderer();

  test('produces non-empty bytes starting with the PDF file signature', () async {
    final ReportDocument document = ReportDocument(
      title: 'Daily Report',
      subtitle: '2030-01-01',
      generatedAt: DateTime(2030, 1, 2),
      sections: <ReportSection>[
        const ReportSection(
          title: 'Overview',
          fields: <ReportField>[ReportField('Planned minutes', '60')],
          paragraphs: <String>['A short reflection paragraph.'],
          bullets: <String>['Logged one craving event.'],
        ),
      ],
    );

    final Uint8List bytes = await renderer.render(document);
    expect(bytes, isNotEmpty);
    // Every PDF file starts with "%PDF-".
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('renders a document with no sections without throwing', () async {
    final ReportDocument document = ReportDocument(title: 'Empty report', generatedAt: DateTime(2030, 1, 1));
    final Uint8List bytes = await renderer.render(document);
    expect(bytes, isNotEmpty);
  });

  test('renders deeply nested subsections without throwing', () async {
    ReportSection deepSection = const ReportSection(title: 'Leaf', fields: <ReportField>[ReportField('a', 'b')]);
    for (int i = 0; i < 8; i++) {
      deepSection = ReportSection(title: 'Level $i', subsections: <ReportSection>[deepSection]);
    }

    final ReportDocument document = ReportDocument(
      title: 'Report',
      generatedAt: DateTime(2030, 1, 1),
      sections: <ReportSection>[deepSection],
    );

    final Uint8List bytes = await renderer.render(document);
    expect(bytes, isNotEmpty);
  });
}
