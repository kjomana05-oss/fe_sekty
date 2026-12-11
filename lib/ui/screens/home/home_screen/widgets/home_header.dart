import 'package:fe_sekty/ui/screens/home/home_screen/widgets/notification_button.dart';
import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:flutter/material.dart';

/// Top row of the home screen: app logo and notifications button.
class HomeHeader extends StatelessWidget {
  final bool hasUnreadNotifications;
  final VoidCallback onNotificationsTap;

  const HomeHeader({
    super.key,
    required this.hasUnreadNotifications,
    required this.onNotificationsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Image.asset(
              AppAssets.logo,
              height: 20,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              semanticLabel: 'FE SEKTY',
            ),
          ),
        ),
        NotificationButton(
          hasUnread: hasUnreadNotifications,
          onTap: onNotificationsTap,
        ),
      ],
    );
  }
}
