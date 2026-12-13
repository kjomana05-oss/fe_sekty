import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// يفتح bottom sheet أبيض بحواف دائرية ومقبض سحب.
/// [child] قابل للتمرير، لذا تتسع الـ sheets الطويلة حتى على الشاشات الصغيرة.
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true, // يسمح للـ sheets الطويلة (التقويم) بأخذ حجم محتواها
    backgroundColor: AppColors.whiteColor,
    constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusL + 4),
      ),
    ),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, AppSizes.spaceL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // مقبض السحب
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.beigeTapsColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.spaceL),
            builder(context),
          ],
        ),
      ),
    ),
  );
}

/// عنوان الـ sheet بخط مائل، وعنوان فرعي صغير، وزر إغلاق دائري.
class SheetHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const SheetHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppStyles.headline.copyWith(fontSize: 21)),
              const SizedBox(height: 2),
              Text(subtitle, style: AppStyles.cardSubtitle),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.spaceM),
        // زر الإغلاق
        Material(
          color: AppColors.beigeTapsColor.withValues(alpha: 0.6),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.pop(context), // يغلق الـ sheet
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Icon(
                Icons.close,
                size: 20,
                color: AppColors.blackColor,
                semanticLabel: 'Close',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
