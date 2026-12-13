import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// سطر بأسلوب "Have an account? Sign in" تحت الزر الرئيسي.
/// ينقسم إلى سطرين لو كبُر حجم الخط، بدل أن يخرج عن الشاشة.
class AuthFooterLink extends StatelessWidget {
  final String question; // السؤال بالخط العادي
  final String action; // الرابط القابل للضغط
  final VoidCallback onTap;

  const AuthFooterLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.spaceM),
      // Wrap بدل Row حتى ينزل الرابط لسطر جديد عند الحاجة.
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('$question ', style: AppStyles.body),
          AuthTextLink(text: action, onTap: onTap),
        ],
      ),
    );
  }
}

/// نص أخضر داكن عريض قابل للضغط ("Sign in"، "Forgot password?").
class AuthTextLink extends StatelessWidget {
  final String text;
  final VoidCallback? onTap; // null = معطّل

  const AuthTextLink({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      child: Padding(
        // مساحة ضغط أكبر بدون تغيير الشكل.
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceXS,
          vertical: AppSizes.spaceS,
        ),
        child: Text(
          text,
          style: AppStyles.body.copyWith(
            // رمادي عند التعطيل، أخضر داكن عند التفعيل.
            color: onTap == null
                ? AppColors.grayColor
                : AppColors.darkGreenColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
