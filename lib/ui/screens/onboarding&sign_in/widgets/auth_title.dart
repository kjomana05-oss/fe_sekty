import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// مربع أيقونة أخضر داكن (اختياري)، وعنوان مائل، ونص فرعي رمادي.
class AuthTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  /// نص عريض يُضاف بعد [subtitle] (مثل الإيميل المخفي جزئيًا في شاشة 08).
  final String? boldSuffix;

  /// أيقونة SVG تظهر في المربع الأخضر فوق العنوان (07، 08، 09).
  final String? iconAsset;

  final TextAlign textAlign; // محاذاة النص (بداية أو منتصف)

  const AuthTitle({
    super.key,
    required this.title,
    required this.subtitle,
    this.boldSuffix,
    this.iconAsset,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double tileSize = AppSizes.scaled(width, 46); // يتغير مع عرض الشاشة
    final bool centered = textAlign == TextAlign.center;

    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (iconAsset != null) ...[
          Container(
            width: tileSize,
            height: tileSize,
            padding: EdgeInsets.all(tileSize * 0.24),
            decoration: BoxDecoration(
              color: AppColors.darkGreenColor,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            child: SvgPicture.asset(iconAsset!), // الأيقونات بيج بالفعل
          ),
          const SizedBox(height: AppSizes.spaceL + 4),
        ],
        Text(
          title,
          textAlign: textAlign,
          style: AppStyles.headline.copyWith(
            fontSize: AppSizes.scaled(width, 24), // حجم يتناسب مع الشاشة
          ),
        ),
        const SizedBox(height: AppSizes.spaceS),
        // النص الفرعي، ومعه جزء عريض اختياري في آخره.
        Text.rich(
          TextSpan(
            text: subtitle,
            children: [
              if (boldSuffix != null)
                TextSpan(
                  text: boldSuffix,
                  style: const TextStyle(
                    color: AppColors.blackColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          textAlign: textAlign,
          style: AppStyles.body,
        ),
      ],
    );
  }
}
