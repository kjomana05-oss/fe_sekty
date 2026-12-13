import 'package:fe_sekty/data/services/auth_repository.dart';
import 'package:fe_sekty/data/services/user_session.dart';
import 'package:fe_sekty/ui/reusable_widget/custom_elevated_botton.dart';
import 'package:fe_sekty/ui/reusable_widget/loading_button.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_footer_link.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_scaffold.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_text_field.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_title.dart';
import 'package:fe_sekty/utils/helpers/validators.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// شاشة 06 · تسجيل الدخول. Sign in ← Home، و"Forgot password?" ← 07،
/// و"Sign up" ← 05.
/// (بدون تسجيل دخول Google وبدون فاصل "or"، حسب التصميم.)
class SignIn extends StatefulWidget {
  // مصدر عمليات الحساب (حاليًا Mock).
  final AuthRepository repository;

  const SignIn({super.key, this.repository = const MockAuthRepository()});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final _formKey = GlobalKey<FormState>(); // للتحقق من الفورم عند الإرسال
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitted = false; // الأخطاء تظهر أثناء الكتابة بعد أول محاولة فقط
  bool _isLoading = false; // أثناء إرسال الطلب

  @override
  void dispose() {
    // التخلص من الـ controllers.
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isLoading) return; // منع الضغط المتكرر
    FocusManager.instance.primaryFocus?.unfocus(); // إغلاق الكيبورد
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return; // توقف لو فيه أخطاء

    // نحفظهم قبل الـ await لاستخدامهم بأمان بعده.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isLoading = true);
    try {
      await widget.repository.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      TextInput.finishAutofillContext(); // عرض حفظ كلمة المرور
      UserSession.start(_emailController.text); // حفظ المستخدم (لتحديد جامعته)
      // تم الدخول: تصبح Home الشاشة الوحيدة، فزر Back يخرج من التطبيق.
      navigator.pushNamedAndRemoveUntil(
        AppRoutes.homeRouteName,
        (route) => false,
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  void _goToCreateAccount() {
    // استبدال (وليس push) حتى لا يتنقل Back ذهابًا وإيابًا بين 05 و06.
    Navigator.pushReplacementNamed(context, AppRoutes.createAccountRouteName);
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
                title: 'Please sign in',
                subtitle: 'Welcome back. Sign in to pick up your route.',
              ),
              const SizedBox(height: AppSizes.spaceXL),
              AuthTextField(
                label: 'Email',
                hintText: 'name@university.edu.eg',
                controller: _emailController,
                enabled: !_isLoading,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: Validators.validateUniversityEmail, // .edu.eg فقط
              ),
              const SizedBox(height: AppSizes.spaceL),
              AuthTextField(
                label: 'Password',
                hintText: 'Enter your password',
                controller: _passwordController,
                isPassword: true,
                enabled: !_isLoading,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                maxLength: Validators.passwordMaxLength, // 64 حرفًا كحد أقصى
                // مطلوبة وبطول 8 أحرف على الأقل.
                validator: Validators.signInPassword,
                onFieldSubmitted: (_) => _signIn(),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AuthTextLink(
                  text: 'Forgot password?',
                  // معطّل أثناء التحميل، وإلا يفتح شاشة استعادة كلمة المرور.
                  onTap: _isLoading
                      ? null
                      : () => Navigator.pushNamed(
                          context,
                          AppRoutes.passwordRecoveryRouteName,
                        ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceS),
              // زر التحميل يحل محل زر Sign in أثناء الطلب.
              _isLoading
                  ? const LoadingButton(label: 'Signing in…')
                  : CustomElevatedButton(text: 'Sign in', onPressed: _signIn),
            ],
          ),
        ),
      ),
      // في هذه الشاشة رابط التسجيل فقط هو الموجود في الأسفل.
      bottom: AuthFooterLink(
        question: "Don't have an account?",
        action: 'Sign up',
        onTap: _isLoading ? () {} : _goToCreateAccount,
      ),
    );
  }
}
