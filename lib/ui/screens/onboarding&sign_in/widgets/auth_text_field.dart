import 'package:fe_sekty/ui/reusable_widget/form_field_label.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// خانة نص بعنوان (label) لشاشات الـ auth.
/// - [isPassword] تخفي النص وتضيف أيقونة عين للإظهار/الإخفاء.
/// - [prefixText] تعرض مربع بادئة ثابت داخل الخانة (مثل "+20").
class AuthTextField extends StatefulWidget {
  final String label; // العنوان فوق الخانة
  final String hintText; // النص الإرشادي داخل الخانة
  final TextEditingController controller;
  final String? Function(String?)? validator; // دالة التحقق
  final TextInputType keyboardType;
  final TextInputAction textInputAction; // افتراضيًا: الانتقال للخانة التالية
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;
  final bool isPassword;
  final String? prefixText;
  final bool enabled;

  /// عدد الأسطر المسموح بها لرسالة الخطأ (1 لخانتي الاسم نصف العرض).
  final int errorMaxLines;

  /// حجم خط رسالة الخطأ؛ `null` يُبقي الافتراضي من الـ theme (12).
  final double? errorFontSize;

  /// حد أقصى صارم للإدخال (الأحرف الزائدة، كتابةً أو لصقًا، تُحذف).
  /// لا يظهر عدّاد للأحرف.
  final int? maxLength;

  /// نص رمادي تحت الخانة (مثل قاعدة كلمة المرور)؛ تحل محله رسالة الخطأ
  /// طالما الخانة غير صحيحة.
  final String? helperText;

  /// المسافة قبل النص / رسالة الخطأ داخل الخانة.
  static const double horizontalPadding = AppSizes.spaceL - 2;

  /// ستايل الخطأ المستخدم مع [errorFontSize]: بدون تباعد إضافي بين الأحرف
  /// (الـ theme يضيف 0.4)، حتى تتسع الرسائل الطويلة في سطر واحد.
  static TextStyle compactErrorStyle(double fontSize) =>
      TextStyle(fontSize: fontSize, letterSpacing: 0);

  const AuthTextField({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.onFieldSubmitted,
    this.isPassword = false,
    this.prefixText,
    this.enabled = true,
    this.errorMaxLines = 2,
    this.errorFontSize,
    this.maxLength,
    this.helperText,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late bool _obscured = widget.isPassword; // كلمة المرور تبدأ مخفية

  // حدود الخانة بلون وسُمك محددين.
  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusS + 2),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormFieldLabel(widget.label), // العنوان فوق الخانة
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          enabled: widget.enabled,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          inputFormatters: [
            ...?widget.inputFormatters,
            // تطبيق الحد الأقصى للأحرف لو تم تحديده.
            if (widget.maxLength != null)
              LengthLimitingTextInputFormatter(widget.maxLength),
          ],
          autofillHints: widget.autofillHints,
          onFieldSubmitted: widget.onFieldSubmitted,
          obscureText: _obscured,
          // إيقاف الاقتراحات والتصحيح التلقائي لكلمات المرور.
          enableSuggestions: !widget.isPassword,
          autocorrect: !widget.isPassword,
          style: const TextStyle(color: AppColors.blackColor, fontSize: 14),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(
              color: AppColors.grayColor.withValues(alpha: 0.6),
              fontSize: 14,
            ),
            helperText: widget.helperText,
            helperMaxLines: 2,
            helperStyle: const TextStyle(
              color: AppColors.grayColor,
              fontSize: 12,
            ),
            errorMaxLines: widget.errorMaxLines, // حد أسطر رسالة الخطأ
            errorStyle: widget.errorFontSize == null
                ? null
                : AuthTextField.compactErrorStyle(widget.errorFontSize!),
            filled: true,
            fillColor: AppColors.whiteColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AuthTextField.horizontalPadding,
              vertical: AppSizes.spaceM + 2,
            ),
            prefixIcon: widget.prefixText == null
                ? null
                : _PrefixBox(text: widget.prefixText!),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
            // أيقونة العين لإظهار/إخفاء كلمة المرور.
            suffixIcon: widget.isPassword
                ? IconButton(
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.grayColor,
                      size: 20,
                    ),
                    tooltip: _obscured ? 'Show password' : 'Hide password',
                  )
                : null,
            // الحدود: بيج عادي، أخضر عند التركيز، أحمر عند الخطأ.
            enabledBorder: _border(AppColors.beigeTapsColor),
            disabledBorder: _border(AppColors.beigeTapsColor),
            focusedBorder: _border(AppColors.darkGreenColor, 1.4),
            errorBorder: _border(AppColors.redColor),
            focusedErrorBorder: _border(AppColors.redColor, 1.4),
          ),
        ),
      ],
    );
  }
}

/// مربع كود الدولة "+20" في بداية خانة الهاتف.
class _PrefixBox extends StatelessWidget {
  final String text;

  const _PrefixBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: AppSizes.spaceM),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceM + 2),
      // خط فاصل بين الكود والرقم.
      decoration: const BoxDecoration(
        border: Border(right: BorderSide(color: AppColors.beigeTapsColor)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.blackColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
