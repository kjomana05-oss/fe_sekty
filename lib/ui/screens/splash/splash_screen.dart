import 'dart:math' as math;

import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_router.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

/// route البدء الذي يقف خلف الـ splash الوحيد في التطبيق.
///
/// الشعار يعرضه الـ native (system) splash فقط، والمُعدّ في
/// flutter_native_splash.yaml. يبقى هذا الـ splash على الشاشة بينما يجهّز هذا
/// الـ route الشاشة [nextRouteName]؛ ثم يُحرَّر ويُخفيه النظام بتأثير fade
/// مباشرة إلى الشاشة الجاهزة. لذلك يُرسم الشعار بطبقة واحدة، مرة واحدة، ولا
/// يُعاد عرضه.
///
/// هذا الـ widget يرسم الشعار نفسه في المكان نفسه كبديل فقط، تحسّبًا لظهور
/// إطار منه (مثلًا على جهاز بطيء).
class SplashScreen extends StatefulWidget {
  /// عرض الشعار بوحدة dp. يجب أن يطابق مقاس الشعار في صور الـ native splash
  /// (720 px بكثافة 4x = 180 dp)؛ راجع flutter_native_splash.yaml.
  static const double logoWidth = 180;

  final String nextRouteName; // الشاشة التي تُفتح بعد الـ splash

  const SplashScreen({
    super.key,
    this.nextRouteName = AppRoutes.onboardingRouteName,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// أقل مدة يبقى فيها الـ splash بعد بدء التطبيق، حتى لا يومض الشعار
  /// ويختفي سريعًا على الأجهزة السريعة.
  static const Duration _minDisplayDuration = Duration(milliseconds: 900);

  /// أقل هامش يُترك على كل جانب في الشاشات الضيقة جدًا.
  static const double _minSideMargin = 24;

  bool _started = false; // يضمن تجهيز الشاشة التالية مرة واحدة فقط

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return; // didChangeDependencies قد تُستدعى أكثر من مرة
    _started = true;
    _prepareNextScreen();
  }

  Future<void> _prepareNextScreen() async {
    final Stopwatch shownFor = Stopwatch()..start();

    // فك ترميز صور الشاشة التالية الآن، لتظهر مكتملة لحظة اختفاء الـ splash
    // (صورة onboarding كبيرة الحجم).
    try {
      await Future.wait([
        precacheImage(const AssetImage(AppAssets.onboarding_1), context),
        precacheImage(const AssetImage(AppAssets.logo), context),
      ]);
    } catch (_) {
      // صورة مفقودة يجب ألا تُبقي التطبيق عالقًا على الـ splash أبدًا.
    }

    final Duration remaining = _minDisplayDuration - shownFor.elapsed; // الوقت المتبقي لإكمال الحد الأدنى للعرض
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);

    if (!mounted) { // الـ widget أُزيل: نحرر الـ native splash فقط
      FlutterNativeSplash.remove();
      return;
    }

    // الانتقال إلى الشاشة التالية بدون animation: يحدث ذلك تحت الـ native
    // splash، الذي يوفّر الانتقال الوحيد (fade).
    Navigator.pushReplacement(
      context,
      PageRouteBuilder<void>(
        settings: RouteSettings(name: widget.nextRouteName),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, _, _) =>
            AppRouter.routes[widget.nextRouteName]!(context),
      ),
    );

    // تحرير الـ native splash بعد أن يتم تخطيط (layout) الشاشة التالية.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => FlutterNativeSplash.remove(),
    );
  }

  double _logoWidthFor(double screenWidth) {
    // قبل أن يُبلغ الـ engine عن مقاس الشاشة يكون العرض 0؛ نستخدم حينها
    // مقاس التصميم بدل قيمة سالبة.
    if (screenWidth <= 0) return SplashScreen.logoWidth;
    return math.min(
      SplashScreen.logoWidth,
      screenWidth - 2 * _minSideMargin,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beigeBackGroundColor,
      body: Center(
        child: Image.asset(
          AppAssets.logo_full,
          width: _logoWidthFor(MediaQuery.sizeOf(context).width),
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          gaplessPlayback: true,
          semanticLabel: 'FE SEKTY. One route, one ride.',
        ),
      ),
    );
  }
}
