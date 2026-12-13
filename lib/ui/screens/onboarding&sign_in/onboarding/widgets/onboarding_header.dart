import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// هيدر الـ onboarding: الشعار يسارًا ورقم الصفحة (مثل "1 / 3") يمينًا.
class OnboardingHeader extends StatelessWidget {
  final int currentIndex;
  final int count;

  const OnboardingHeader({
    super.key,
    required this.currentIndex,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Pill(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Image.asset(AppAssets.logo, height: 14),
        ),
        _Pill(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            '${currentIndex + 1} / $count', // الفهرس يبدأ من 0 لذا نضيف 1
            style: const TextStyle(
              color: AppColors.blackColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// حاوية بيضاء على شكل كبسولة.
class _Pill extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _Pill({required this.child, required this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}
