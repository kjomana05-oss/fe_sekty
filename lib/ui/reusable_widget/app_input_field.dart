import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';

/// حقل نص أبيض بحواف دائرية يُستخدم في نماذج السائق.
class AppInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool enabled;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;

  // أيقونة/زر اختياري في آخر الحقل (مثلًا زر الدبوس)؛ null = نفس الشكل القديم
  final Widget? suffixIcon;

  const AppInputField({
    super.key,
    required this.controller,
    required this.hintText,
    this.enabled = true,
    this.textInputAction = TextInputAction.done,
    this.validator,
    this.suffixIcon,
  });

  // يبني إطارًا دائريًا بلون وسُمك محددين لكل حالة من حالات الحقل
  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      textCapitalization: TextCapitalization.words,
      textInputAction: textInputAction,
      // إعادة التحقق أثناء الكتابة حتى يختفي الخطأ فور تصحيحه.
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: validator,
      style: const TextStyle(color: AppColors.blackColor, fontSize: 15),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: AppColors.grayColor.withValues(alpha: 0.6),
          fontSize: 15,
        ),
        suffixIcon: suffixIcon, // جوه الإطار من غير ما يغيّر حدوده
        filled: true,
        fillColor: AppColors.whiteColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceL,
          vertical: AppSizes.spaceL,
        ),
        enabledBorder: _border(AppColors.beigeTapsColor),
        disabledBorder: _border(AppColors.beigeTapsColor),
        focusedBorder: _border(AppColors.darkGreenColor, 1.4),
        errorBorder: _border(AppColors.redColor),
        focusedErrorBorder: _border(AppColors.redColor, 1.4),
      ),
    );
  }
}
