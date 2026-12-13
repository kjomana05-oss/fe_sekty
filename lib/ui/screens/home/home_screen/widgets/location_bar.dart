import 'package:fe_sekty/data/models/location_model.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// شريط "My location" يعرض العنوان الحالي مع زر Update.
class LocationBar extends StatelessWidget {
  final LocationModel? location;
  final bool isUpdating;
  final VoidCallback onUpdate;

  const LocationBar({
    super.key,
    required this.location,
    required this.isUpdating,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final String address = location?.address ?? 'Locating…'; // نص مؤقت حتى يصل الموقع

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.beigeBackGroundColor,
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              size: 20,
              color: AppColors.darkGreenColor,
            ),
          ),
          const SizedBox(width: AppSizes.spaceS + 2),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('My location', style: AppStyles.caption),
                const SizedBox(height: 2),
                Text(
                  address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.label,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.spaceS),
          _UpdateButton(isUpdating: isUpdating, onPressed: onUpdate),
        ],
      ),
    );
  }
}

/// زر Update: يعرض مؤشر تحميل بدل النص أثناء تحديث الموقع.
class _UpdateButton extends StatelessWidget {
  final bool isUpdating;
  final VoidCallback onPressed;

  const _UpdateButton({required this.isUpdating, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isUpdating ? null : onPressed, // تعطيل الزر أثناء التحديث
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkGreenColor,
        foregroundColor: AppColors.whiteColor,
        // الإبقاء على لون الهوية أثناء التحميل بدل التحول إلى الرمادي.
        disabledBackgroundColor: AppColors.darkGreenColor,
        disabledForegroundColor: AppColors.whiteColor,
        elevation: 0,
        minimumSize: const Size(76, 38),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusS),
        ),
        textStyle: AppStyles.button,
      ),
      child: isUpdating
          ? const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.whiteColor,
              ),
            )
          : const Text('Update'),
    );
  }
}
