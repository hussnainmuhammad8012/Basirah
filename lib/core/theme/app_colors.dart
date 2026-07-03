/// Defines the Basirah color palette.
///
/// This file is the single source of truth for brand colors. Widgets and
/// theme setup should reference these constants instead of hardcoding hex
/// values, so the visual identity can be adjusted from one place.
library;

import 'package:flutter/material.dart';

/// Static color palette for Basirah, matching the calm blue/teal/indigo
/// identity described in the implementation plan (section 7.1 and 11.1).
abstract final class AppColors {
  static const Color primary = Color(0xFF2563EB);
  static const Color secondary = Color(0xFF14B8A6);
  static const Color accent = Color(0xFF312E81);

  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color text = Color(0xFF0F172A);
  static const Color subtitle = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);

  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);

  /// Brand gradient used sparingly for splash/logo, timer progress ring,
  /// primary empty states, and report cover pages.
  static const List<Color> brandGradient = <Color>[
    Color(0xFF14B8A6),
    Color(0xFF2563EB),
    Color(0xFF312E81),
  ];
}
