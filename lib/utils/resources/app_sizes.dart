/// قيم المسافات وأنصاف أقطار الحواف المشتركة، ودوال مساعدة للمقاسات المتجاوبة.
abstract final class AppSizes {
  // أنصاف أقطار الحواف (border radius)
  static const double radiusS = 10;
  static const double radiusM = 14;
  static const double radiusL = 20;

  // مقاييس المسافات بين العناصر
  static const double spaceXS = 4;
  static const double spaceS = 8;
  static const double spaceM = 12;
  static const double spaceL = 16;
  static const double spaceXL = 24;

  /// عرض الهاتف الذي رُسمت عليه التصاميم.
  static const double designWidth = 375;

  /// المحتوى لا يتمدد أعرض من هذه القيمة (الهواتف الكبيرة والقابلة للطي).
  static const double maxContentWidth = 520;

  /// الهامش الأفقي للشاشة، ويزداد قليلًا في الهواتف الأعرض.
  static double screenPadding(double screenWidth) =>
      (screenWidth * 0.053).clamp(16.0, 28.0); // 5.3% من العرض بين 16 و28

  /// يغيّر حجم [base] بنسبة عرض الشاشة إلى [designWidth]، مع حدود دنيا وعليا
  /// حتى لا يصبح النص صغيرًا أو كبيرًا جدًا.
  static double scaled(
    double screenWidth,
    double base, {
    double min = 0.85,
    double max = 1.15,
  }) =>
      base * (screenWidth / designWidth).clamp(min, max);
}
