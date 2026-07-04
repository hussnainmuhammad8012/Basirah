/// Custom rich-text editor wrapper wrapping `flutter_quill` (plan section 4.9).
///
/// Ensures toolbar styles, input borders, placeholder text, and typography
/// fit the Basirah color scheme and spacing rules.
library;

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class BasirahRichTextEditor extends StatelessWidget {
  const BasirahRichTextEditor({
    super.key,
    required this.controller,
    required this.label,
    this.focusNode,
    this.placeholder,
    this.maxHeight = 250,
    this.readOnly = false,
  });

  final QuillController controller;
  final String label;
  final FocusNode? focusNode;
  final String? placeholder;
  final double maxHeight;
  final bool readOnly;

  /// Helper to safely initialize a QuillController from database storage.
  /// Handles legacy plain text gracefully by wrapping it.
  static QuillController createController(String? jsonString) {
    if (jsonString == null || jsonString.trim().isEmpty) {
      return QuillController.basic();
    }
    try {
      final dynamic decoded = jsonDecode(jsonString);
      if (decoded is List) {
        return QuillController(
          document: Document.fromJson(decoded),
          selection: const TextSelection.collapsed(offset: 0),
        );
      }
    } catch (_) {
      // Fallback
    }
    // Convert plain text to minimal delta representation
    final Document doc = Document()..insert(0, jsonString.endsWith('\n') ? jsonString : '$jsonString\n');
    return QuillController(
      document: doc,
      selection: const TextSelection.collapsed(offset: 0),
    );
  }

  /// Encodes a QuillController document to its JSON string representation.
  /// Returns null if the document is empty.
  static String? encodeController(QuillController controller) {
    final String plainText = controller.document.toPlainText();
    if (plainText.trim().isEmpty) {
      return null;
    }
    return jsonEncode(controller.document.toDelta().toJson());
  }

  @override
  Widget build(BuildContext context) {
    controller.readOnly = readOnly;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.text,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (!readOnly) ...<Widget>[
                QuillSimpleToolbar(
                  controller: controller,
                  config: const QuillSimpleToolbarConfig(
                    showFontFamily: false,
                    showFontSize: false,
                    showBoldButton: true,
                    showItalicButton: true,
                    showUnderLineButton: false,
                    showStrikeThrough: false,
                    showColorButton: false,
                    showBackgroundColorButton: false,
                    showClearFormat: false,
                    showAlignmentButtons: false,
                    showHeaderStyle: false,
                    showListNumbers: true,
                    showListBullets: true,
                    showListCheck: true,
                    showCodeBlock: false,
                    showQuote: false,
                    showIndent: false,
                    showLink: false,
                    showUndo: false,
                    showRedo: false,
                    showSearchButton: false,
                    showSubscript: false,
                    showSuperscript: false,
                    showInlineCode: false,
                    multiRowsDisplay: false,
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
              ],
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight, minHeight: 100),
                child: QuillEditor.basic(
                  controller: controller,
                  focusNode: focusNode,
                  config: QuillEditorConfig(
                    placeholder: placeholder,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    autoFocus: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A lightweight, stateless widget to render rich text in read-only mode.
/// Suitable for placing inside scrollable detail screens.
class BasirahRichTextDisplay extends StatelessWidget {
  const BasirahRichTextDisplay({
    super.key,
    required this.jsonString,
    this.style,
  });

  final String? jsonString;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (jsonString == null || jsonString!.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    
    final QuillController controller = BasirahRichTextEditor.createController(jsonString);
    controller.readOnly = true;
    
    return QuillEditor.basic(
      controller: controller,
      focusNode: FocusNode(),
      config: const QuillEditorConfig(
        scrollable: false,
        autoFocus: false,
        padding: EdgeInsets.zero,
        showCursor: false,
        enableInteractiveSelection: true,
      ),
    );
  }
}
