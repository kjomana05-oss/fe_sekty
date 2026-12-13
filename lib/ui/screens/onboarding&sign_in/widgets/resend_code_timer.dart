import 'dart:async';

import 'package:fe_sekty/ui/screens/onboarding&sign_in/widgets/auth_footer_link.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// عدّاد "Resend code in 00:59". عند 00:00 يتحول إلى رابط
/// "Resend code" قابل للضغط؛ وبعد إعادة الإرسال يبدأ العدّ من جديد.
class ResendCodeTimer extends StatefulWidget {
  final int seconds; // مدة العدّ بالثواني

  /// يرسل كودًا جديدًا؛ والعدّاد يبدأ من جديد عند انتهائه.
  final Future<void> Function() onResend;

  const ResendCodeTimer({super.key, this.seconds = 59, required this.onResend});

  @override
  State<ResendCodeTimer> createState() => _ResendCodeTimerState();
}

class _ResendCodeTimerState extends State<ResendCodeTimer> {
  Timer? _timer;
  late int _remaining; // الثواني المتبقية
  bool _isSending = false; // جاري إرسال كود جديد

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel(); // لا يعمل العدّاد بعد إغلاق الشاشة
    super.dispose();
  }

  // بدء العدّ التنازلي (أو إعادته) من البداية.
  void _start() {
    _timer?.cancel();
    setState(() => _remaining = widget.seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) timer.cancel(); // التوقف عند الصفر
      setState(() => _remaining--);
    });
  }

  // إعادة إرسال الكود ثم إعادة تشغيل العدّاد.
  Future<void> _resend() async {
    setState(() => _isSending = true);
    try {
      await widget.onResend();
      if (mounted) _start();
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  /// 59 ← "00:59"
  String get _formatted {
    final String minutes = (_remaining ~/ 60).toString().padLeft(2, '0');
    final String seconds = (_remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    // العدّ مستمر: عرض الوقت المتبقي.
    if (_remaining > 0) {
      return Text.rich(
        TextSpan(
          text: 'Resend code in ',
          children: [
            TextSpan(
              text: _formatted,
              style: const TextStyle(
                color: AppColors.blackColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
        style: AppStyles.body,
      );
    }
    // انتهى العدّاد: رابط مفعّل (معطّل أثناء تنفيذ الطلب).
    return Center(
      child: AuthTextLink(
        text: _isSending ? 'Sending…' : 'Resend code',
        onTap: _isSending ? null : _resend,
      ),
    );
  }
}
