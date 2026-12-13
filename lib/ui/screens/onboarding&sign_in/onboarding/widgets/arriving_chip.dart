import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// شريحة بيضاء صغيرة تعرض "Arriving in" والوقت المتوقع للوصول فوق صورة الـ onboarding.
class ArrivingChip extends StatelessWidget {
  final String time;

  const ArrivingChip({super.key, required this.time});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [ // ظل خفيف ليبرز فوق الصورة
          BoxShadow(
            color: AppColors.blackColor.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Arriving in',
            style: TextStyle(color: AppColors.grayColor, fontSize: 10),
          ),
          Text(
            time,
            style: const TextStyle(
              color: AppColors.blackColor,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
