import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';

/// بديل غير قابل للضغط لـ CustomElevatedButton أثناء تنفيذ عملية
/// ("Uploading…", "Publishing…"). بنفس حجمه وشكله.
class LoadingButton extends StatelessWidget {
  final String label;

  const LoadingButton({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: AppColors.darkGreenColor.withValues(alpha: 0.85), // أخضر أبهت قليلًا للدلالة على الانشغال
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.whiteColor,
              ),
            ),
            const SizedBox(width: AppSizes.spaceM),
            Text(
              label,
              style: const TextStyle(color: AppColors.whiteColor, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
