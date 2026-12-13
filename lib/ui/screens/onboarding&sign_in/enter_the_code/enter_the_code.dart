import 'package:fe_sekty/data/services/auth_repository.dart';
import 'package:fe_sekty/ui/reusable_widget/custom_elevated_botton.dart';
import 'package:fe_sekty/ui/reusable_widget/loading_button.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_scaffold.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_title.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/otp_input.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/resend_code_timer.dart';
import 'package:fe_sekty/utils/helpers/email_masker.dart';
import 'package:fe_sekty/utils/helpers/validators.dart';
import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// شاشة 08 · إدخال الكود. تستقبل الإيميل من شاشة 07 كـ route argument.
/// زر Verify ← شاشة 09 (ومعه الإيميل + الكود).
class EnterTheCode extends StatefulWidget {
  // مصدر عمليات الحساب (حاليًا Mock).
  final AuthRepository repository;

  const EnterTheCode({super.key, this.repository = const MockAuthRepository()});

  @override
  State<EnterTheCode> createState() => _EnterTheCodeState();
}

class _EnterTheCodeState extends State<EnterTheCode> {
  String _code = ''; // الأرقام المكتوبة حتى الآن
  String? _error; // تظهر تحت مربعات الكود
  bool _isLoading = false; // أثناء التحقق من الكود

  /// الإيميل المُرسل من شاشة 07 (فارغ لو فُتحت الشاشة مباشرة).
  String get _email =>
      (ModalRoute.of(context)?.settings.arguments as String?) ?? '';

  void _onCodeChanged(String code) {
    setState(() {
      _code = code;
      if (_error != null) _error = Validators.otp(code); // يختفي الخطأ عند التصحيح
    });
  }

  Future<void> _verify() async {
    if (_isLoading) return; // منع الضغط المتكرر
    FocusManager.instance.primaryFocus?.unfocus(); // إغلاق الكيبورد
    final String? error = Validators.otp(_code); // لازم 5 أرقام
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    // نحفظهم قبل الـ await لاستخدامهم بأمان بعده.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isLoading = true);
    try {
      await widget.repository.verifyResetCode(email: _email, code: _code);
      if (!mounted) return;
      setState(() => _isLoading = false);
      // فتح شاشة 09 وتمرير الإيميل والكود لاستخدامهما عند تغيير كلمة المرور.
      navigator.pushNamed(
        AppRoutes.changePasswordRouteName,
        arguments: PasswordResetArgs(email: _email, code: _code),
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = error.message; // رسالة الخطأ تظهر تحت المربعات
      });
      messenger.hideCurrentSnackBar();
    }
  }

  /// إعادة إرسال الكود (يستدعيها العداد عند الوصول إلى 00:00).
  Future<void> _resend() async {
    final messenger = ScaffoldMessenger.of(context);
    await widget.repository.sendResetCode(_email);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('A new code is on its way.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final String email = _email;
    return AuthScaffold(
      canPop: !_isLoading, // منع الرجوع أثناء الطلب
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTitle(
            iconAsset: AppAssets.mail_icon, // أيقونة البريد
            title: 'Enter the code',
            // لو الإيميل غير متوفر نعرض نصًا عامًا بدون الإيميل.
            subtitle: email.isEmpty
                ? 'We sent a ${Validators.otpLength}-digit code to your email.'
                : 'We sent a ${Validators.otpLength}-digit code to\n',
            // الإيميل بخط عريض ومخفي جزئيًا (مثل m•••••6@cu.edu.eg).
            boldSuffix: email.isEmpty ? null : '${EmailMasker.mask(email)}.',
          ),
          const SizedBox(height: AppSizes.spaceXL),
          OtpInput(
            length: Validators.otpLength, // 5 مربعات
            hasError: _error != null, // حدود حمراء عند الخطأ
            enabled: !_isLoading,
            onChanged: _onCodeChanged,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.spaceS),
              child: Text(
                _error!,
                style: AppStyles.cardSubtitle.copyWith(
                  color: AppColors.redColor,
                ),
              ),
            ),
          const SizedBox(height: AppSizes.spaceXL),
          ResendCodeTimer(onResend: _resend), // عداد "Resend code in 00:59"
        ],
      ),
      // زر التحميل يحل محل زر Verify أثناء الطلب.
      bottom: _isLoading
          ? const LoadingButton(label: 'Verifying…')
          : CustomElevatedButton(text: 'Verify', onPressed: _verify),
    );
  }
}
