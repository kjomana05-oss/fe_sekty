import 'package:fe_sekty/ui/reusable_widget/app_back_button.dart';
import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:flutter/material.dart';

/// الشريط العلوي لكل شاشات الـ auth: زر الرجوع على اليسار، وشعار FE.SEKTY
/// على اليمين.
class AuthHeader extends StatelessWidget {
  /// افتراضيًا يغلق الشاشة الحالية (مع احترام PopScope).
  final VoidCallback? onBack;

  const AuthHeader({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    return Row(
      children: [
        AppBackButton(
          size: 36,
          onTap: onBack ?? () => Navigator.maybePop(context),
        ),
        const Spacer(), // يدفع الشعار إلى اليمين
        Image.asset(
          AppAssets.logo,
          height: (width * 0.045).clamp(15.0, 22.0), // يتغير مع حجم الهاتف
          semanticLabel: 'FE.SEKTY',
        ),
      ],
    );
  }
}
