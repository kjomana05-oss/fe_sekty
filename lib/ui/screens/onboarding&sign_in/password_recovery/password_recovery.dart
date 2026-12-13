import 'package:fe_sekty/data/services/auth_repository.dart';
import 'package:fe_sekty/ui/reusable_widget/custom_elevated_botton.dart';
import 'package:fe_sekty/ui/reusable_widget/loading_button.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_scaffold.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_text_field.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_title.dart';
import 'package:fe_sekty/utils/helpers/validators.dart';
import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';

/// شاشة 07 · استعادة كلمة المرور. ترسل كودًا ثم تفتح شاشة 08 ومعها الإيميل.
class PasswordRecovery extends StatefulWidget {
  // مصدر عمليات الحساب (حاليًا Mock).
  final AuthRepository repository;

  const PasswordRecovery({
    super.key,
    this.repository = const MockAuthRepository(),
  });

  @override
  State<PasswordRecovery> createState() => _PasswordRecoveryState();
}

class _PasswordRecoveryState extends State<PasswordRecovery> {
  final _formKey = GlobalKey<FormState>(); // للتحقق من الفورم عند الإرسال
  final _emailController = TextEditingController();

  bool _submitted = false; // الأخطاء تظهر أثناء الكتابة بعد أول محاولة فقط
  bool _isLoading = false; // أثناء إرسال الطلب

  @override
  void dispose() {
    _emailController.dispose(); // التخلص من الـ controller
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_isLoading) return; // منع الضغط المتكرر
    FocusManager.instance.primaryFocus?.unfocus(); // إغلاق الكيبورد
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return; // توقف لو الإيميل غير صحيح

    // نحفظهم قبل الـ await لاستخدامهم بأمان بعده.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final String email = _emailController.text.trim();
    setState(() => _isLoading = true);
    try {
      await widget.repository.sendResetCode(email);
      if (!mounted) return;
      setState(() => _isLoading = false);
      // فتح شاشة 08 وتمرير الإيميل لعرضه مخفيًا جزئيًا.
      navigator.pushNamed(AppRoutes.enterTheCodeRouteName, arguments: email);
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      canPop: !_isLoading, // منع الرجوع أثناء الطلب
      body: Form(
        key: _formKey,
        // قبل أول إرسال لا تظهر أخطاء؛ بعده يُعاد التحقق مع كل تعديل.
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthTitle(
              iconAsset: AppAssets.lock_icon, // أيقونة القفل
              title: 'Password recovery',
              subtitle:
                  "Enter your email and we'll send you a code to reset your "
                  'password.',
            ),
            const SizedBox(height: AppSizes.spaceXL),
            AuthTextField(
              label: 'Email',
              hintText: 'name@university.edu.eg',
              controller: _emailController,
              enabled: !_isLoading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              validator: Validators.validateUniversityEmail, // .edu.eg فقط
              onFieldSubmitted: (_) => _sendCode(),
            ),
          ],
        ),
      ),
      // زر التحميل يحل محل زر Reset password أثناء الطلب.
      bottom: _isLoading
          ? const LoadingButton(label: 'Sending code…')
          : CustomElevatedButton(text: 'Reset password', onPressed: _sendCode),
    );
  }
}
