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
import 'package:flutter/services.dart';

/// شاشة 09 · تغيير كلمة المرور. تستقبل [PasswordResetArgs] من شاشة 08.
/// زر Change password ← شاشة 10.
class ChangePassword extends StatefulWidget {
  // مصدر عمليات الحساب (حاليًا Mock).
  final AuthRepository repository;

  const ChangePassword({
    super.key,
    this.repository = const MockAuthRepository(),
  });

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final _formKey = GlobalKey<FormState>(); // للتحقق من الفورم عند الإرسال
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _submitted = false; // الأخطاء تظهر أثناء الكتابة بعد أول محاولة فقط
  bool _isLoading = false; // أثناء إرسال الطلب

  @override
  void dispose() {
    // التخلص من الـ controllers.
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (_isLoading) return; // منع الضغط المتكرر
    FocusManager.instance.primaryFocus?.unfocus(); // إغلاق الكيبورد
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return; // توقف لو فيه أخطاء

    // الإيميل والكود القادمان من شاشة 08.
    final args =
        ModalRoute.of(context)?.settings.arguments as PasswordResetArgs?;
    // نحفظهم قبل الـ await لاستخدامهم بأمان بعده.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isLoading = true);
    try {
      await widget.repository.resetPassword(
        email: args?.email ?? '',
        code: args?.code ?? '',
        newPassword: _newPasswordController.text,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      TextInput.finishAutofillContext(); // عرض حفظ كلمة المرور الجديدة
      navigator.pushNamed(AppRoutes.passwordChangedRouteName); // شاشة 10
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
        child: AutofillGroup(
          // اطلب حفظ كلمة المرور فقط بعد إرسال ناجح.
          onDisposeAction: AutofillContextAction.cancel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthTitle(
                iconAsset: AppAssets.key_icon, // أيقونة المفتاح
                title: 'Change password',
                // نفس نص القاعدة المعروض تحت كلمة المرور في Create account.
                subtitle:
                    'Choose a new password. '
                    '${Validators.passwordRequirements}',
              ),
              const SizedBox(height: AppSizes.spaceXL),
              AuthTextField(
                label: 'New password',
                hintText: 'New password',
                controller: _newPasswordController,
                isPassword: true,
                enabled: !_isLoading,
                autofillHints: const [AutofillHints.newPassword],
                maxLength: Validators.passwordMaxLength, // 64 حرفًا كحد أقصى
                // من 8 إلى 64 حرفًا مع حرف كبير وحرف صغير ورقم.
                validator: Validators.validatePassword,
              ),
              const SizedBox(height: AppSizes.spaceL),
              AuthTextField(
                label: 'Confirm password',
                hintText: 'Repeat new password',
                controller: _confirmPasswordController,
                isPassword: true,
                enabled: !_isLoading,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                maxLength: Validators.passwordMaxLength, // 64 حرفًا كحد أقصى
                // تُقارن بما هو مكتوب حاليًا في خانة "New password".
                validator: (value) => Validators.confirmPassword(
                  value,
                  _newPasswordController.text,
                ),
                onFieldSubmitted: (_) => _changePassword(),
              ),
            ],
          ),
        ),
      ),
      // زر التحميل يحل محل زر Change password أثناء الطلب.
      bottom: _isLoading
          ? const LoadingButton(label: 'Saving…')
          : CustomElevatedButton(
              text: 'Change password',
              onPressed: _changePassword,
            ),
    );
  }
}
