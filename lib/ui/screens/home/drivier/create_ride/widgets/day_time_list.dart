import 'package:fe_sekty/utils/helpers/date_time_formatter.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// بطاقة تعرض كل يوم مختار مع pill موعد الالتقاء الخاص به.
class DayTimeList extends StatelessWidget {
  /// اليوم (مرتب) ← دقائق موعد الالتقاء.
  final Map<DateTime, int> schedule;
  final ValueChanged<DateTime> onTimeTap;

  const DayTimeList({
    super.key,
    required this.schedule,
    required this.onTimeTap,
  });

  @override
  Widget build(BuildContext context) {
    final entries = schedule.entries.toList();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: AppColors.beigeTapsColor),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceM + 2),
      child: Column(
        children: [
          for (int i = 0; i < entries.length; i++) ...[
            if (i > 0) // فاصل بين الصفوف فقط، وليس قبل الأول
              const Divider(height: 1, color: AppColors.beigeTapsColor),
            _DayTimeRow(
              day: entries[i].key,
              minutes: entries[i].value,
              onTap: () => onTimeTap(entries[i].key),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayTimeRow extends StatelessWidget {
  final DateTime day;
  final int minutes;
  final VoidCallback onTap;

  const _DayTimeRow({
    required this.day,
    required this.minutes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.spaceM),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateTimeFormatter.dayLabel(day),
                  style: AppStyles.label.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                const Text('Pickup time', style: AppStyles.caption),
              ],
            ),
          ),
          _TimePill(label: DateTimeFormatter.time(minutes), onTap: onTap),
        ],
      ),
    );
  }
}

/// pill بيج بشكل dropdown يعرض الوقت؛ ويفتح sheet الوقت عند الضغط.
class _TimePill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TimePill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      side: const BorderSide(color: AppColors.beigeTapsColor),
    );
    return Material(
      color: AppColors.beigeBackGroundColor,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: AppStyles.label.copyWith(fontSize: 14)),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: AppColors.blackColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
