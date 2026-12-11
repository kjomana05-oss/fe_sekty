/// Shared spacing, radius and responsive sizing helpers.
abstract final class AppSizes {
  static const double radiusS = 10;
  static const double radiusM = 14;
  static const double radiusL = 20;

  static const double spaceXS = 4;
  static const double spaceS = 8;
  static const double spaceM = 12;
  static const double spaceL = 16;
  static const double spaceXL = 24;

  /// Width of the phone the designs were drawn for.
  static const double designWidth = 375;

  /// Content never stretches wider than this (large phones, foldables).
  static const double maxContentWidth = 520;

  /// Horizontal screen padding that grows slightly on wider phones.
  static double screenPadding(double screenWidth) =>
      (screenWidth * 0.053).clamp(16.0, 28.0);

  /// Scales [base] proportionally to the screen width relative to
  /// [designWidth], clamped so text never gets too small or too large.
  static double scaled(
    double screenWidth,
    double base, {
    double min = 0.85,
    double max = 1.15,
  }) =>
      base * (screenWidth / designWidth).clamp(min, max);
}
