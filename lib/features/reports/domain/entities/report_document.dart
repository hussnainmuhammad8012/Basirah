/// Format-agnostic report content model (plan section 7.12, "Report
/// formats": Markdown and PDF).
///
/// Every report type (daily, weekly, goal, craving pattern, ...) is built
/// by a `Build*ReportUseCase` into one of these trees. `MarkdownReportRenderer`
/// and `PdfReportRenderer` both consume the same [ReportDocument], so
/// there is exactly one place that understands "what a daily report
/// contains" and exactly one place each that understands "how to lay out
/// Markdown" / "how to lay out a PDF page" — adding a twelfth report type
/// later never touches either renderer.
library;

/// One row of "label: value" content inside a [ReportSection].
class ReportField {
  const ReportField(this.label, this.value);

  final String label;
  final String value;

  @override
  bool operator ==(Object other) =>
      other is ReportField && other.label == label && other.value == value;

  @override
  int get hashCode => Object.hash(label, value);
}

/// One heading plus its direct field rows, list items, and nested
/// subsections. Sections nest to represent things like a goal report's
/// requirement tree or a weekly report's per-day breakdown.
class ReportSection {
  const ReportSection({
    required this.title,
    this.fields = const <ReportField>[],
    this.paragraphs = const <String>[],
    this.bullets = const <String>[],
    this.imagePaths = const <String>[],
    this.subsections = const <ReportSection>[],
  });

  final String title;

  /// Short "label: value" facts, rendered as a compact list.
  final List<ReportField> fields;

  /// Free-text paragraphs (e.g. reflections, lessons, why-this-goal notes).
  final List<String> paragraphs;

  /// Short unordered list items (e.g. one line per logged event).
  final List<String> bullets;

  final List<String> imagePaths;

  final List<ReportSection> subsections;

  bool get isEmpty =>
      fields.isEmpty && paragraphs.isEmpty && bullets.isEmpty && imagePaths.isEmpty && subsections.every((ReportSection s) => s.isEmpty);
}

/// The complete content of one generated report, independent of whether
/// it will be rendered to Markdown or PDF.
class ReportDocument {
  const ReportDocument({
    required this.title,
    this.subtitle,
    required this.generatedAt,
    this.sections = const <ReportSection>[],
  });

  final String title;
  final String? subtitle;
  final DateTime generatedAt;
  final List<ReportSection> sections;
}
