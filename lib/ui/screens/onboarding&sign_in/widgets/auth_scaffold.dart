import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_header.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';

/// الهيكل المشترك لشاشات الـ auth (05–10):
/// الهيدر، ومحتوى قابل للتمرير، ومنطقة [bottom] (الزر الرئيسي + الرابط)
/// تثبت في أسفل الشاشات الطويلة، وتتمرر مع الفورم في الشاشات القصيرة
/// أو عند فتح الكيبورد.
class AuthScaffold extends StatelessWidget {
  final Widget body; // محتوى الشاشة
  final Widget bottom; // الزر الرئيسي والرابط في الأسفل

  /// إجراء زر الرجوع؛ افتراضيًا يغلق الشاشة الحالية.
  final VoidCallback? onBack;

  /// `false` أثناء تنفيذ طلب، حتى لا يقطعه زر Back.
  final bool canPop;

  /// يُستدعى بدل الرجوع العادي عندما يكون [canPop] بـ false (شاشة 10).
  final VoidCallback? onBlockedPop;

  const AuthScaffold({
    super.key,
    required this.body,
    required this.bottom,
    this.onBack,
    this.canPop = true,
    this.onBlockedPop,
  });

  @override
  Widget build(BuildContext context) {
    // هامش أفقي يكبر قليلًا مع الشاشات الأعرض.
    final double horizontalPadding = AppSizes.screenPadding(
      MediaQuery.sizeOf(context).width,
    );
    const double verticalPadding = AppSizes.spaceL;

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBlockedPop?.call(); // الرجوع ممنوع: نفّذ البديل
      },
      child: Scaffold(
        backgroundColor: AppColors.beigeBackGroundColor,
        // الـ Scaffold يقلّص محتواه فوق الكيبورد
        // (MediaQuery.viewInsets)، فيبقى الـ scroll view بالأسفل في المتناول.
        resizeToAvoidBottomInset: true,
        body: GestureDetector(
          // الضغط في أي مكان خارج الخانات يغلق الكيبورد.
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                // عرض مريح للقراءة على التابلت والأجهزة القابلة للطي.
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    // سحب الشاشة يغلق الكيبورد.
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: verticalPadding,
                    ),
                    child: ConstrainedBox(
                      // بطول الشاشة على الأقل، حتى يدفع spaceBetween
                      // الجزء [bottom] للأسفل؛ والمحتوى الأطول يتمرر ببساطة.
                      // (بدون IntrinsicHeight: لأن بعض الأبناء تستخدم LayoutBuilder.)
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - verticalPadding * 2,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // الجزء العلوي: الهيدر ثم محتوى الشاشة.
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AuthHeader(onBack: onBack),
                              const SizedBox(height: AppSizes.spaceXL),
                              body,
                            ],
                          ),
                          // الجزء السفلي: الزر الرئيسي والرابط.
                          Padding(
                            padding: const EdgeInsets.only(
                              top: AppSizes.spaceXL, // مسافة في الشاشات القصيرة
                            ),
                            child: bottom,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
