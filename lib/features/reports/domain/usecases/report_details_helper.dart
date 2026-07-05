import '../../../../core/utils/delta_text_codec.dart';
import '../../../craving_logs/domain/entities/craving_event.dart';
import '../../../procrastination_logs/domain/entities/procrastination_event.dart';
import '../entities/report_document.dart';
import '../rendering/report_format_utils.dart';

class ReportDetailsHelper {
  const ReportDetailsHelper._();

  static ReportSection buildDetailedCravingsSection(
    List<CravingEvent> cravingEvents,
    Map<String, String> cravingCatalogNames,
  ) {
    return ReportSection(
      title: 'Detailed Cravings Log',
      fields: <ReportField>[
        ReportField('Total Events', '${cravingEvents.length}'),
      ],
      subsections: cravingEvents.map((CravingEvent e) {
        final List<String> details = <String>[];
        if (e.locationText != null && e.locationText!.trim().isNotEmpty) {
          details.add('Location/Context: ${e.locationText}');
        }
        if (e.environment != null) {
          final String env = (DeltaTextCodec.decodeToPlainText(e.environment) ?? '').trim();
          if (env.isNotEmpty) {
            details.add('Environment details: $env');
          }
        }
        if (e.trigger != null) {
          final String trig = (DeltaTextCodec.decodeToPlainText(e.trigger) ?? '').trim();
          if (trig.isNotEmpty) {
            details.add('Trigger: $trig');
          }
        }
        if (e.experience != null) {
          final String exp = (DeltaTextCodec.decodeToPlainText(e.experience) ?? '').trim();
          if (exp.isNotEmpty) {
            details.add('Experience: $exp');
          }
        }
        if (e.whatHappened != null) {
          final String wh = (DeltaTextCodec.decodeToPlainText(e.whatHappened) ?? '').trim();
          if (wh.isNotEmpty) {
            details.add('What happened: $wh');
          }
        }
        if (e.whatHelped != null) {
          final String whp = (DeltaTextCodec.decodeToPlainText(e.whatHelped) ?? '').trim();
          if (whp.isNotEmpty) {
            details.add('What helped (what worked): $whp');
          }
        }
        if (e.whatMadeWorse != null) {
          final String wmw = (DeltaTextCodec.decodeToPlainText(e.whatMadeWorse) ?? '').trim();
          if (wmw.isNotEmpty) {
            details.add('What made it worse: $wmw');
          }
        }

        return ReportSection(
          title: '${cravingCatalogNames[e.cravingCatalogId] ?? e.freeTextName ?? "Craving"} at ${ReportFormatUtils.dateTime(e.occurredAt)}',
          fields: <ReportField>[
            ReportField('Intensity', '${e.intensityRating ?? "-"}/10'),
            ReportField('Outcome', ReportFormatUtils.titleCaseFromCamel(e.outcome.name)),
            ReportField('Cause', ReportFormatUtils.titleCaseFromCamel(e.causeType.name)),
          ],
          bullets: details,
        );
      }).toList(),
    );
  }

  static ReportSection buildDetailedProcrastinationSection(
    List<ProcrastinationEvent> procrastinationEvents,
    Map<String, String> procrastinationCatalogNames,
  ) {
    return ReportSection(
      title: 'Detailed Procrastination Log',
      fields: <ReportField>[
        ReportField('Total Events', '${procrastinationEvents.length}'),
      ],
      subsections: procrastinationEvents.map((ProcrastinationEvent e) {
        final List<String> details = <String>[];
        if (e.requirementPart != null) {
          final String part = (DeltaTextCodec.decodeToPlainText(e.requirementPart) ?? '').trim();
          if (part.isNotEmpty) {
            details.add('Delayed requirement part: $part');
          }
        }
        if (e.whyThisPartCausedDelay != null) {
          final String why = (DeltaTextCodec.decodeToPlainText(e.whyThisPartCausedDelay) ?? '').trim();
          if (why.isNotEmpty) {
            details.add('Why (what failed): $why');
          }
        }
        if (e.emotionalState != null && e.emotionalState!.trim().isNotEmpty) {
          details.add('Emotional state: ${e.emotionalState}');
        }
        if (e.whatFixedIt != null) {
          final String fix = (DeltaTextCodec.decodeToPlainText(e.whatFixedIt) ?? '').trim();
          if (fix.isNotEmpty) {
            details.add('What fixed it (what worked): $fix');
          }
        }
        if (e.howReturned != null) {
          final String ret = (DeltaTextCodec.decodeToPlainText(e.howReturned) ?? '').trim();
          if (ret.isNotEmpty) {
            details.add('How returned: $ret');
          }
        }
        if (e.note != null) {
          final String n = (DeltaTextCodec.decodeToPlainText(e.note) ?? '').trim();
          if (n.isNotEmpty) {
            details.add('Notes: $n');
          }
        }

        return ReportSection(
          title: '${procrastinationCatalogNames[e.procrastinationCatalogId] ?? "Procrastination"} at ${ReportFormatUtils.dateTime(e.startedAt)}',
          fields: <ReportField>[
            ReportField('Duration', '${e.durationMinutes ?? "-"} min'),
            ReportField('Outcome', ReportFormatUtils.titleCaseFromCamel(e.outcome.name)),
            ReportField('Difficulty', '${e.difficultyRating ?? "-"}/10'),
            ReportField('Clarity', '${e.clarityRating ?? "-"}/10'),
            ReportField('Energy', '${e.energyRating ?? "-"}/10'),
          ],
          bullets: details,
        );
      }).toList(),
    );
  }
}
