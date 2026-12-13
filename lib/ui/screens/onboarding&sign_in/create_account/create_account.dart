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

/// شاشة 05 · إنشاء حساب. زر Register ← الصفحة الرئيسية (Home)، ورابط
/// "Sign in" ← شاشة 06.
class CreateAccount extends StatefulWidget {
  // مصدر عمليات الحساب (حاليًا Mock، ويُستبدل لاحقًا بالـ backend).
  final AuthRepository repository;

  const CreateAccount({
    super.key,
    this.repository = const MockAuthRepository(),
  });

  @override
  State<CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends State<CreateAccount> {
  final _formKey = GlobalKey<FormState>(); // مفتاح الفورم للتحقق عند الإرسال
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitted = false; // نُظهر الأخطاء أثناء الكتابة فقط بعد أول محاولة
  bool _isLoading = false; // أثناء إرسال الطلب

  /// أقل من هذا العرض تُعرض خانتا الاسم فوق بعض بدل جنبًا إلى جنب.
  static const double _nameRowMinWidth = 300;

  @override
  void dispose() {
    // التخلص من الـ controllers لتجنب تسريب الذاكرة.
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_isLoading) return; // منع الضغط المتكرر أثناء التحميل
    FocusManager.instance.primaryFocus?.unfocus(); // إغلاق الكيبورد
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return; // توقف لو فيه أخطاء

    // نحفظهم قبل الـ await حتى نستخدمهم بأمان بعده.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isLoading = true);
    try {
      await widget.repository.register(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      TextInput.finishAutofillContext(); // عرض حفظ كلمة المرور الجديدة
      UserSession.start(_emailController.text); // حفظ المستخدم (لتحديد جامعته)
      // تم التسجيل: تصبح Home الشاشة الوحيدة، فزر Back يخرج من التطبيق.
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

  void _goToSignIn() {
    // استبدال (وليس push) حتى لا يتنقل Back ذهابًا وإيابًا بين 05 و06.
    Navigator.pushReplacementNamed(context, AppRoutes.signInRouteName);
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
                title: 'Create account',
                subtitle: 'Use your university email to get verified.',
              ),
              const SizedBox(height: AppSizes.spaceXL),
              _buildNameFields(), // الاسم الأول والأخير
              const SizedBox(height: AppSizes.spaceL),
              AuthTextField(
                label: 'Phone number',
                hintText: '10 0000 0000',
                controller: _phoneController,
                prefixText: '+20', // كود مصر ثابت داخل الخانة
                enabled: !_isLoading,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly, // أرقام فقط
                  LengthLimitingTextInputFormatter(10), // 10 أرقام بعد +20
                ],
                validator: Validators.egyptianPhone,
              ),
              const SizedBox(height: AppSizes.spaceL),
              AuthTextField(
                label: 'University email',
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
                hintText: 'Create a password',
                // القاعدة كاملة تحت الخانة (تحل محلها رسالة الخطأ عند عدم الصحة).
                helperText: Validators.passwordRequirements,
                controller: _passwordController,
                isPassword: true,
                enabled: !_isLoading,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                maxLength: Validators.passwordMaxLength, // 64 حرفًا كحد أقصى
                // من 8 إلى 64 حرفًا مع حرف كبير وحرف صغير ورقم.
                validator: Validators.validatePassword,
                onFieldSubmitted: (_) => _register(),
              ),
            ],
          ),
        ),
      ),
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // زر التحميل يحل محل زر Register أثناء الطلب.
          _isLoading
              ? const LoadingButton(label: 'Creating account…')
              : CustomElevatedButton(text: 'Register', onPressed: _register),
          AuthFooterLink(
            question: 'Have an account?',
            action: 'Sign in',
            onTap: _isLoading ? () {} : _goToSignIn,
          ),
        ],
      ),
    );
  }

  /// المسافة بين خانتي First name و Last name.
  static const double _nameGap = AppSizes.spaceS + 2;

  /// أحجام خط رسالة الخطأ التي نجرّبها لخانتي الاسم، من الأكبر للأصغر.
  static const double _maxNameErrorSize = 11;
  static const double _minNameErrorSize = 9;

  /// أكبر حجم خط للخطأ (من 11 إلى 9) تتسع فيه الرسالة الأطول
  /// ("Please enter your first name.") في سطر واحد داخل [fieldWidth].
  /// يراعي تكبير الخط من إعدادات النظام لدى المستخدم.
  double _nameErrorFontSize(double fieldWidth) {
    final double available =
        fieldWidth - AuthTextField.horizontalPadding * 2; // هوامش رسالة الخطأ
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    // نفس الستايل الأساسي الذي ترسم به الخانة رسالة الخطأ (theme bodySmall).
    final TextStyle base =
        Theme.of(context).textTheme.bodySmall ?? const TextStyle();
    final TextPainter painter = TextPainter(
      textDirection: Directionality.of(context),
      maxLines: 1,
      textScaler: scaler,
    );
    double size = _maxNameErrorSize;
    // نصغّر الخط بمقدار نصف نقطة حتى تتسع الرسالة في سطر واحد.
    for (; size > _minNameErrorSize; size -= 0.5) {
      painter.text = TextSpan(
        text: Validators.nameRequiredMessage('first name'),
        style: base.merge(AuthTextField.compactErrorStyle(size)),
      );
      painter.layout();
      if (painter.width <= available) break; // اتسعت الرسالة
    }
    painter.dispose();
    return size;
  }

  /// الاسم الأول والأخير جنبًا إلى جنب؛ وفوق بعض في الشاشات الضيقة جدًا.
  Widget _buildNameFields() {
    // دالة مساعدة تبني خانة اسم واحدة بنفس الإعدادات.
    Widget nameField({
      required String label,
      required String fieldName,
      required TextEditingController controller,
      required String autofillHint,
      required double errorFontSize,
    }) => AuthTextField(
      label: label,
      hintText: label,
      controller: controller,
      enabled: !_isLoading,
      textCapitalization: TextCapitalization.words,
      autofillHints: [autofillHint],
      errorMaxLines: 1, // الرسالة كاملة تبقى دائمًا في سطر واحد
      errorFontSize: errorFontSize,
      validator: (value) =>
          Validators.requiredName(value, fieldName: fieldName),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool stacked = constraints.maxWidth < _nameRowMinWidth;
        // عرض خانة اسم واحدة، يُستخدم لتحديد حجم نص الخطأ.
        final double fieldWidth = stacked
            ? constraints.maxWidth
            : (constraints.maxWidth - _nameGap) / 2;
        final double errorSize = _nameErrorFontSize(fieldWidth);

        final Widget firstName = nameField(
          label: 'First name',
          fieldName: 'first name',
          controller: _firstNameController,
          autofillHint: AutofillHints.givenName,
          errorFontSize: errorSize,
        );
        final Widget lastName = nameField(
          label: 'Last name',
          fieldName: 'last name',
          controller: _lastNameController,
          autofillHint: AutofillHints.familyName,
          errorFontSize: errorSize,
        );

        if (stacked) {
          // شاشة ضيقة جدًا: الخانتان فوق بعض.
          return Column(
            children: [
              firstName,
              const SizedBox(height: AppSizes.spaceL),
              lastName,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start, // الأخطاء تمتد للأسفل
          children: [
            Expanded(child: firstName),
            const SizedBox(width: _nameGap),
            Expanded(child: lastName),
          ],
        );
      },
    );
  }
}
