/// Handles the actual file-writing and OS share sheet for exported
/// reports (plan section 7.12, "Implement share/save flow" and section
/// 4.10's privacy rule: "Exported report location should be user-
/// controlled").
///
/// Kept out of `domain/` because it touches the filesystem and platform
/// channels (`path_provider`, `share_plus`, `printing`) — this is purely
/// an I/O adapter around already-rendered content, not a business rule.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class ReportExportService {
  const ReportExportService();

  /// Writes [markdown] to a temporary `.md` file and opens the OS share
  /// sheet, which lets the user send it to another app or save it to a
  /// location of their choosing.
  Future<void> shareMarkdown(String markdown, {required String fileName, String? subject}) async {
    final Directory dir = await getTemporaryDirectory();
    final File file = File('${dir.path}/$fileName.md');
    await file.writeAsString(markdown);
    await Share.shareXFiles(
      <XFile>[XFile(file.path, mimeType: 'text/markdown')],
      subject: subject,
    );
  }

  /// Opens the OS share sheet for [bytes] as a `.pdf` file, via the
  /// `printing` package (which also lets the user print directly on
  /// platforms that support it).
  Future<void> sharePdf(Uint8List bytes, {required String fileName}) {
    return Printing.sharePdf(bytes: bytes, filename: '$fileName.pdf');
  }
}
