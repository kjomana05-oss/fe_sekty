import 'package:fe_sekty/ui/reusable_widget/custom_elevated_botton.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_scaffold.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_title.dart';
import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';

/// شاشة 10 · تم تغيير كلمة المرور. زر "Back to login" (وزر/إيماءة الرجوع)
/// يعيدان إلى شاشة 06 ويحذفان شاشات الاستعادة (07–09) من السجل.
class PasswordChanged extends StatelessWidget {
  const PasswordChanged({super.key});

  void _backToLogin(BuildContext context) {
    // نُبقي فقط ما كان تحت مسار الـ auth (الـ onboarding)، ثم نفتح Sign in.
    // لو الـ onboarding غير موجود في الـ stack، تصبح Sign in الشاشة الوحيدة.
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.signInRouteName,
      (route) => route.settings.name == AppRoutes.onboardingRouteName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double badgeSize = AppSizes.scaled(width, 64); // يتغير مع عرض الشاشة

    return AuthScaffold(
      canPop: false, // لا معنى للرجوع إلى 09 بعد تغيير كلمة المرور
      onBlockedPop: () => _backToLogin(context), // رجوع النظام ← Sign in
      onBack: () => _backToLogin(context), // زر الرجوع ← Sign in
      body: Padding(
        // يضع الرسالة تقريبًا في منتصف الشاشة كما في التصميم.
        padding: EdgeInsets.only(top: MediaQuery.sizeOf(context).height * 0.16),
        child: Column(
          children: [
            // هالة خفيفة حول علامة الصح.
            Container(
              padding: EdgeInsets.all(badgeSize * 0.12),
              decoration: BoxDecoration(
                color: AppColors.darkGreenColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                AppAssets.check_image,
                width: badgeSize,
                height: badgeSize,
                semanticLabel: 'Success',
              ),
            ),
            const SizedBox(height: AppSizes.spaceXL),
            const AuthTitle(
              title: 'Password has been\nchanged',
              subtitle:
                  "Don't worry, we'll let you know if there's ever a problem "
                  'with your account.',
              textAlign: TextAlign.center, // نص في المنتصف
            ),
          ],
        ),
      ),
      bottom: CustomElevatedButton(
        text: 'Back to login',
        onPressed: () => _backToLogin(context),
      ),
    );
  }
}
