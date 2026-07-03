/// Defines shared spacing, radius, and animation duration constants.
///
/// Keeping these values centralized enforces the plan's requirement for
/// generous spacing, calm layouts, and short, subtle transitions
/// (150ms-300ms per section 4.14 and 11.2).
library;

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const double radiusSm = 8;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
}
