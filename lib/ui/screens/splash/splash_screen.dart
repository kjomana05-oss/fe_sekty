import 'dart:math' as math;

import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_router.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

/// Start-up route behind the app's single splash.
///
/// The logo is shown by the native (system) splash only, configured in
/// flutter_native_splash.yaml. That splash stays on screen while this route
/// prepares [nextRouteName]; then it is released and the system fades it
/// straight into the ready screen. The logo is therefore drawn by one layer,
/// once, and never replayed.
///
/// This widget draws the same logo in the same place only as a stand-in, in
/// case a frame of it ever becomes visible (e.g. a slow device).
class SplashScreen extends StatefulWidget {
  /// Logo width in dp. Must match the logo size baked into the native splash
  /// images (720 px at 4x density = 180 dp); see flutter_native_splash.yaml.
  static const double logoWidth = 180;

  final String nextRouteName;

  const SplashScreen({
    super.key,
    this.nextRouteName = AppRoutes.onboardingRouteName,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// Minimum time the splash stays once the app has started, so the logo
  /// never just flickers past on fast devices.
  static const Duration _minDisplayDuration = Duration(milliseconds: 900);

  /// Minimum gap kept on each side on very narrow screens.
  static const double _minSideMargin = 24;

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _prepareNextScreen();
  }

  Future<void> _prepareNextScreen() async {
    final Stopwatch shownFor = Stopwatch()..start();

    // Decode the next screen's images now, so it appears complete the moment
    // the splash fades out (the onboarding illustration is large).
    try {
      await Future.wait([
        precacheImage(const AssetImage(AppAssets.onboarding_1), context),
        precacheImage(const AssetImage(AppAssets.logo), context),
      ]);
    } catch (_) {
      // A missing image must never keep the app stuck on the splash.
    }

    final Duration remaining = _minDisplayDuration - shownFor.elapsed;
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);

    if (!mounted) {
      FlutterNativeSplash.remove();
      return;
    }

    // Swap to the next screen without an animation: it happens underneath
    // the native splash, which provides the only (fade) transition.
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

    // Release the native splash once the next screen has been laid out.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => FlutterNativeSplash.remove(),
    );
  }

  double _logoWidthFor(double screenWidth) {
    // Before the engine reports the screen size the width is 0; use the
    // design size then instead of a negative value.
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
