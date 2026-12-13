import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// أنماط النصوص المشتركة. غيّر اللون أو الحجم باستخدام `copyWith` في مكان
/// الاستخدام بدل تعريف أنماط جديدة لمرة واحدة.
abstract final class AppStyles {
  /// عنوان كبير مائل يُستخدم لعناوين الشاشات (onboarding، home).
  static const TextStyle headline = TextStyle(
    color: AppColors.blackColor,
    fontSize: 26,
    height: 1.15,
    fontWeight: FontWeight.w800,
    fontStyle: FontStyle.italic,
  );

  /// نص الفقرات العادي.
  static const TextStyle body = TextStyle(
    color: AppColors.grayColor,
    fontSize: 13,
    height: 1.5,
  );

  /// نص الترحيب ("Welcome back").
  static const TextStyle greeting = TextStyle(
    color: AppColors.darkGreenColor,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  /// عنوان البطاقة ونصها الفرعي.
  static const TextStyle cardTitle = TextStyle(
    color: AppColors.blackColor,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle cardSubtitle = TextStyle(
    color: AppColors.grayColor,
    fontSize: 12,
    height: 1.35,
  );

  static const TextStyle caption = TextStyle(
    color: AppColors.grayColor,
    fontSize: 11,
  );

  static const TextStyle label = TextStyle(
    color: AppColors.blackColor,
    fontSize: 13,
    height: 1.25,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle button = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  /// تسميات شريط التنقل السفلي.
  static const TextStyle navLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
  );
}
