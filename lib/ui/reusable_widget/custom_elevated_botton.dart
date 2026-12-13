
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// زر رئيسي أخضر بعرض كامل يُستخدم في أغلب الشاشات.
class CustomElevatedButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const CustomElevatedButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkGreenColor,
        foregroundColor: AppColors.whiteColor,
        minimumSize: Size(double.infinity, 50), // يملأ العرض المتاح بارتفاع 50
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
      ),
    );
  }
}