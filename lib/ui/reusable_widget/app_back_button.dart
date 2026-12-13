import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';

/// زر رجوع أبيض مربع بحواف دائرية (لشاشات النماذج وشاشات تسجيل الدخول).
class AppBackButton extends StatelessWidget {
  final VoidCallback onTap;
  final double size;

  const AppBackButton({super.key, required this.onTap, this.size = 42});

  static const double _radius = AppSizes.radiusS + 2; // نصف قطر موحّد للخلفية والإطار وتأثير الضغط

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      borderRadius: BorderRadius.circular(_radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_radius),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(color: AppColors.beigeTapsColor),
          ),
          child: Icon(
            Icons.arrow_back,
            color: AppColors.blackColor,
            size: size * 0.52, // الأيقونة تكبر مع حجم الزر
            semanticLabel: 'Back',
          ),
        ),
      ),
    );
  }
}
