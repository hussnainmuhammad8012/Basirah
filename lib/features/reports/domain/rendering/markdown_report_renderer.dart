/// Renders a [ReportDocument] to a Markdown string (plan section 7.12,
/// "Report formats": ".md for sending to an external LLM or reading/
/// editing manually").
///
/// Pure and Flutter-independent so it can be unit-tested without a widget
/// tree or a database.
library;

import '../entities/report_document.dart';

class MarkdownReportRenderer {
  const MarkdownReportRenderer();

  String render(ReportDocument document) {
    final StringBuffer buffer = StringBuffer();
    buffer.writeln('# ${document.title}');
    if (document.subtitle != null) {
      buffer.writeln();
      buffer.writeln('_${document.subtitle}_');
    }
    buffer.writeln();
    buffer.writeln('Generated: ${_formatDateTime(document.generatedAt)}');

    for (final ReportSection section in document.sections) {
      _writeSection(buffer, section, depth: 2);
    }

    return buffer.toString().trimRight();
  }

  void _writeSection(StringBuffer buffer, ReportSection section, {required int depth}) {
    if (section.isEmpty) {
      return;
    }

    buffer.writeln();
    buffer.writeln('${'#' * depth.clamp(2, 6)} ${section.title}');

    if (section.fields.isNotEmpty) {
      buffer.writeln();
      for (final ReportField field in section.fields) {
        buffer.writeln('- **${field.label}:** ${field.value}');
      }
    }

    for (final String paragraph in section.paragraphs) {
      buffer.writeln();
      buffer.writeln(paragraph);
    }

    if (section.bullets.isNotEmpty) {
      buffer.writeln();
      for (final String bullet in section.bullets) {
        buffer.writeln('- $bullet');
      }
    }

    if (section.imagePaths.isNotEmpty) {
      buffer.writeln();
      for (final String path in section.imagePaths) {
        buffer.writeln('![Attachment](file://$path)');
      }
    }

    for (final ReportSection subsection in section.subsections) {
      _writeSection(buffer, subsection, depth: depth + 1);
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final DateTime local = dateTime.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} ${two(local.hour)}:${two(local.minute)}';
  }
}
