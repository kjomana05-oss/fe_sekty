import 'package:fe_sekty/utils/helpers/date_time_formatter.dart';
import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// بطاقة "3 days selected · Sun 6, Tue 8, Thu 10 Dec" مع إجراء Change.
/// البطاقة كلها قابلة للضغط وتفتح sheet الأيام.
class DaysSummaryCard extends StatelessWidget {
  /// التواريخ المختارة، مرتبة تصاعديًا.
  final List<DateTime> days;
  final VoidCallback onTap;

  /// إطار أحمر عندما يحاول السائق النشر بدون اختيار أي يوم.
  final bool hasError;

  const DaysSummaryCard({
    super.key,
    required this.days,
    required this.onTap,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasDays = days.isNotEmpty;
    final String title = !hasDays
        ? 'No days selected'
        : '${days.length} ${days.length == 1 ? 'day' : 'days'} selected';
    final String subtitle = hasDays
        ? DateTimeFormatter.daysSummary(days)
        : 'Pick the days you drive to campus';

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusM),
      side: hasError // لون الإطار حسب حالة الخطأ
          ? const BorderSide(color: AppColors.redColor)
          : const BorderSide(color: AppColors.beigeTapsColor),
    );

    return Material(
      color: AppColors.whiteColor,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.spaceM + 2),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.beigeTapsColor.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: SvgPicture.asset(
                  AppAssets.calendar_icon,
                  width: 20,
                  height: 20,
                ),
              ),
              const SizedBox(width: AppSizes.spaceM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppStyles.cardTitle),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.cardSubtitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.spaceS),
              Text(
                hasDays ? 'Change' : 'Choose',
                style: AppStyles.label.copyWith(
                  color: AppColors.darkGreenColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
