/// Unit tests for [MarkdownReportRenderer] (plan section 18, "Unit tests
/// for Markdown generation").
library;

import 'package:basirah/features/reports/domain/entities/report_document.dart';
import 'package:basirah/features/reports/domain/rendering/markdown_report_renderer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final MarkdownReportRenderer renderer = const MarkdownReportRenderer();

  test('renders title, subtitle, and generated timestamp', () {
    final ReportDocument document = ReportDocument(
      title: 'Daily Report',
      subtitle: '2030-01-01',
      generatedAt: DateTime(2030, 1, 2, 9, 5),
    );

    final String markdown = renderer.render(document);
    expect(markdown, contains('# Daily Report'));
    expect(markdown, contains('_2030-01-01_'));
    expect(markdown, contains('Generated: January 2, 2030 at 9:05 AM'));
  });

  test('renders section fields as bold label bullet points', () {
    final ReportDocument document = ReportDocument(
      title: 'Report',
      generatedAt: DateTime(2030, 1, 1),
      sections: <ReportSection>[
        const ReportSection(
          title: 'Overview',
          fields: <ReportField>[ReportField('Planned minutes', '60'), ReportField('Actual minutes', '45')],
        ),
      ],
    );

    final String markdown = renderer.render(document);
    expect(markdown, contains('## Overview'));
    expect(markdown, contains('- **Planned minutes:** 60'));
    expect(markdown, contains('- **Actual minutes:** 45'));
  });

  test('renders paragraphs and bullet lists', () {
    final ReportDocument document = ReportDocument(
      title: 'Report',
      generatedAt: DateTime(2030, 1, 1),
      sections: <ReportSection>[
        const ReportSection(
          title: 'Lessons',
          paragraphs: <String>['Sleep matters more than I thought.'],
          bullets: <String>['Logged a craving at 9pm', 'Logged a craving at 11pm'],
        ),
      ],
    );

    final String markdown = renderer.render(document);
    expect(markdown, contains('Sleep matters more than I thought.'));
    expect(markdown, contains('- Logged a craving at 9pm'));
    expect(markdown, contains('- Logged a craving at 11pm'));
  });

  test('nests subsections with increasing heading depth', () {
    final ReportDocument document = ReportDocument(
      title: 'Goal report',
      generatedAt: DateTime(2030, 1, 1),
      sections: <ReportSection>[
        const ReportSection(
          title: 'Requirements',
          subsections: <ReportSection>[
            ReportSection(title: 'Requirement A', fields: <ReportField>[ReportField('Status', 'Active')]),
          ],
        ),
      ],
    );

    final String markdown = renderer.render(document);
    expect(markdown, contains('## Requirements'));
    expect(markdown, contains('### Requirement A'));
  });

  test('omits empty sections entirely', () {
    final ReportDocument document = ReportDocument(
      title: 'Report',
      generatedAt: DateTime(2030, 1, 1),
      sections: const <ReportSection>[ReportSection(title: 'Nothing here')],
    );

    final String markdown = renderer.render(document);
    expect(markdown, isNot(contains('Nothing here')));
  });

  test('clamps heading depth so deeply nested sections stay valid Markdown', () {
    ReportSection deepSection = const ReportSection(title: 'Leaf', fields: <ReportField>[ReportField('a', 'b')]);
    for (int i = 0; i < 10; i++) {
      deepSection = ReportSection(title: 'Level $i', subsections: <ReportSection>[deepSection]);
    }

    final ReportDocument document = ReportDocument(
      title: 'Report',
      generatedAt: DateTime(2030, 1, 1),
      sections: <ReportSection>[deepSection],
    );

    // Should not throw, and every heading should use between 2 and 6 hashes.
    final String markdown = renderer.render(document);
    for (final String line in markdown.split('\n')) {
      if (line.startsWith('#')) {
        final int hashCount = line.indexOf(' ');
        expect(hashCount, inInclusiveRange(1, 6));
      }
    }
  });
}
