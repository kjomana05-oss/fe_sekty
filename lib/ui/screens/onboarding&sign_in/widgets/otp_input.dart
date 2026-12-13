import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// صف من المربعات، كل مربع لرقم واحد من كود التحقق.
/// - كتابة رقم تنقل المؤشر للمربع التالي.
/// - Backspace في مربع فارغ يرجع للمربع السابق ويمسح رقمه.
/// - لصق الكود كاملًا يملأ كل المربعات.
class OtpInput extends StatefulWidget {
  final int length; // عدد خانات الكود

  /// يُستدعى بالكود الحالي (قد يكون أقصر من [length]).
  final ValueChanged<String> onChanged;

  /// يُستدعى عندما تمتلئ كل المربعات.
  final ValueChanged<String>? onCompleted;

  final bool hasError; // حدود حمراء عند الخطأ
  final bool enabled;

  const OtpInput({
    super.key,
    this.length = 5,
    required this.onChanged,
    this.onCompleted,
    this.hasError = false,
    this.enabled = true,
  });

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  // controller لكل مربع.
  late final List<TextEditingController> _controllers = List.generate(
    widget.length,
    (_) => TextEditingController(),
  );
  // FocusNode لكل مربع، يلتقط ضغطات الكيبورد (للـ Backspace).
  late final List<FocusNode> _focusNodes = List.generate(
    widget.length,
    (index) => FocusNode(onKeyEvent: (_, event) => _onKey(index, event)),
  );

  static const double _gap = AppSizes.spaceM - 2; // المسافة بين المربعات
  static const double _maxBoxWidth = 58; // أقصى عرض للمربع

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < widget.length; i++) {
      // تحديد الرقم عند التركيز، حتى تستبدله الكتابة الجديدة.
      _focusNodes[i].addListener(() {
        if (_focusNodes[i].hasFocus) _selectAll(i);
        setState(() {}); // تحديث لون حدود المربع النشط
      });
    }
    // فتح الكيبورد على أول مربع عند ظهور الشاشة.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.enabled) _focusNodes.first.requestFocus();
    });
  }

  @override
  void dispose() {
    // تحرير الـ controllers والـ focus nodes.
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  // الكود الحالي: أرقام كل المربعات مجمّعة.
  String get _code => _controllers.map((c) => c.text).join();

  // تحديد كل النص داخل المربع.
  void _selectAll(int index) {
    final TextEditingController controller = _controllers[index];
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
  }

  /// Backspace في مربع فارغ ← الرجوع للسابق ومسح رقمه.
  KeyEventResult _onKey(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      _notify();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onChanged(int index, String value) {
    final String digits = value.replaceAll(RegExp(r'\D'), ''); // الأرقام فقط

    if (digits.length > 1) {
      // لصق (أو كتابة فوق) عدة أرقام: توزيعها بدءًا من هذا المربع.
      for (int i = 0; i < digits.length && index + i < widget.length; i++) {
        _controllers[index + i].text = digits[i];
      }
      final int next = (index + digits.length).clamp(0, widget.length - 1);
      _focusNodes[next].requestFocus();
    } else if (digits.length == 1) {
      _controllers[index].text = digits;
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus(); // الانتقال تلقائيًا للتالي
      } else {
        _focusNodes[index].unfocus(); // آخر مربع: إغلاق الكيبورد
      }
    } else if (index > 0) {
      _focusNodes[index - 1].requestFocus(); // تم مسح الرقم: رجوع خطوة
    }
    _notify();
  }

  // إبلاغ الشاشة بالكود الحالي، وبالاكتمال لو امتلأت كل المربعات.
  void _notify() {
    final String code = _code;
    widget.onChanged(code);
    if (code.length == widget.length) widget.onCompleted?.call(code);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // المربعات تتقاسم العرض بالتساوي، لكن لا تكبر جدًا على الشاشات العريضة.
        final double boxWidth =
            ((constraints.maxWidth - _gap * (widget.length - 1)) /
                    widget.length)
                .clamp(36.0, _maxBoxWidth);
        final double boxHeight = boxWidth * 1.1;

        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            for (int i = 0; i < widget.length; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              SizedBox(
                width: boxWidth,
                height: boxHeight,
                child: _buildBox(i, boxWidth),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildBox(int index, double boxWidth) {
    final bool focused = _focusNodes[index].hasFocus;
    // لون الحدود: أحمر عند الخطأ، أخضر عند التركيز، بيج في الوضع العادي.
    final Color borderColor = widget.hasError
        ? AppColors.redColor
        : focused
        ? AppColors.darkGreenColor
        : AppColors.beigeTapsColor;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        border: Border.all(color: borderColor, width: focused ? 1.4 : 1),
      ),
      child: Center(
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          enabled: widget.enabled,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          // يسمح للنظام باقتراح كود الـ SMS تلقائيًا على أول مربع.
          autofillHints: index == 0 ? const [AutofillHints.oneTimeCode] : null,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          showCursor: true,
          cursorColor: AppColors.darkGreenColor,
          style: TextStyle(
            color: AppColors.blackColor,
            fontSize: (boxWidth * 0.4).clamp(16.0, 22.0), // يتناسب مع المربع
            fontWeight: FontWeight.w700,
          ),
          decoration: const InputDecoration(
            border: InputBorder.none,
            isCollapsed: true,
          ),
          onTap: () => _selectAll(index),
          onChanged: (value) => _onChanged(index, value),
        ),
      ),
    );
  }
}
