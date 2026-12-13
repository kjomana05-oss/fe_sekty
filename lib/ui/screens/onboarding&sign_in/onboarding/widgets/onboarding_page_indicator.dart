import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// مؤشر الصفحات: نقطة لكل صفحة، والنقطة النشطة تتمدد وتتلون بالأخضر.
class OnboardingPageIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;

  const OnboardingPageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: List.generate(count, (index) {
        final bool isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: isActive ? 22 : 6, // النقطة النشطة أعرض، والتغيير متحرك
          height: 6,
          decoration: BoxDecoration(
            color: isActive ? AppColors.darkGreenColor : AppColors.beigeTapsColor,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
