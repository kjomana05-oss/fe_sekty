import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// زر الجرس مع نقطة حمراء اختيارية تدل على وجود إشعارات "unread".
class NotificationButton extends StatelessWidget {
  final bool hasUnread;
  final VoidCallback onTap;

  static const double _size = 40; // مقاس الزر المربع

  const NotificationButton({
    super.key,
    required this.hasUnread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: hasUnread ? 'Notifications, unread' : 'Notifications',
      excludeSemantics: true,
      child: Material(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radiusS),
          child: SizedBox.square(
            dimension: _size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SvgPicture.asset(
                  AppAssets.notification_icon,
                  width: 20,
                  height: 20,
                ),
                if (hasUnread) // النقطة الحمراء أعلى يمين الجرس
                  Positioned(
                    top: 9,
                    right: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.redColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.whiteColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
