import 'package:fe_sekty/ui/reusable_widget/app_back_button.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// زر رجوع + عنوان كبير بخط مائل يُستخدم أعلى شاشات النماذج
/// ("Your car"، "Create a ride").
class ScreenHeader extends StatelessWidget {
  final String title;

  /// افتراضيًا يعمل pop للـ route الحالي (مع احترام PopScope).
  final VoidCallback? onBack;

  const ScreenHeader({super.key, required this.title, this.onBack});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    return Row(
      children: [
        AppBackButton(onTap: onBack ?? () => Navigator.maybePop(context)),
        const SizedBox(width: AppSizes.spaceM + 2),
        Expanded(
          child: Text(
            title,
            style: AppStyles.headline.copyWith(
              fontSize: AppSizes.scaled(screenWidth, 26), // حجم الخط يتناسب مع عرض الشاشة
            ),
          ),
        ),
      ],
    );
  }
}
