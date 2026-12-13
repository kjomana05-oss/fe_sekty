import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// بطاقة قابلة للضغط لاختيار الدور ("Join a ride" / "Create a ride").
///
/// [highlighted] تحوّلها إلى النسخة المملوءة باللون الأخضر الداكن.
class RoleActionCard extends StatelessWidget {
  final String iconAsset;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;

  const RoleActionCard({
    super.key,
    required this.iconAsset,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    // الألوان تتبدّل حسب highlighted (بطاقة مملوءة أو بيضاء).
    final Color background =
        highlighted ? AppColors.darkGreenColor : AppColors.whiteColor;
    final Color titleColor =
        highlighted ? AppColors.whiteColor : AppColors.blackColor;
    final Color subtitleColor = highlighted
        ? AppColors.whiteColor.withValues(alpha: 0.75)
        : AppColors.grayColor;
    final Color iconBackground = highlighted
        ? AppColors.whiteColor
        : AppColors.beigeTapsColor.withValues(alpha: 0.6);

    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Material(
        color: background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          side: highlighted
              ? BorderSide.none
              : const BorderSide(color: AppColors.beigeTapsColor),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                  child: SvgPicture.asset(
                    iconAsset,
                    width: 22,
                    height: 22,
                    colorFilter: const ColorFilter.mode(
                      AppColors.darkGreenColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                // يدفع النص إلى الأسفل عندما تكون البطاقة المجاورة أطول،
                // لتتحاذى البطاقتان.
                const Spacer(),
                Text(
                  title,
                  style: AppStyles.cardTitle.copyWith(color: titleColor),
                ),
                const SizedBox(height: AppSizes.spaceXS),
                Text(
                  subtitle,
                  style: AppStyles.cardSubtitle.copyWith(color: subtitleColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
