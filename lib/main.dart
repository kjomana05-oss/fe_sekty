import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_router.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

/// Override for development, e.g. jump straight to a screen with:
/// flutter run --dart-define=INITIAL_ROUTE=/home
const String _initialRoute = String.fromEnvironment(
  'INITIAL_ROUTE',
  defaultValue: AppRoutes.splashRouteName,
);

void main() {
  final WidgetsBinding binding = WidgetsFlutterBinding.ensureInitialized();
  // Keep the native splash (which shows the logo) on screen while the app
  // gets ready. SplashScreen releases it once the next screen is ready.
  if (_initialRoute == AppRoutes.splashRouteName) {
    FlutterNativeSplash.preserve(widgetsBinding: binding);
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Brand colours for surfaces, so page transitions (which fade over the
      // surface colour) never flash Material's default near-white.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.darkGreenColor,
          primary: AppColors.darkGreenColor,
          surface: AppColors.beigeBackGroundColor,
        ),
        scaffoldBackgroundColor: AppColors.beigeBackGroundColor,
      ),
      initialRoute: _initialRoute,
      routes: AppRouter.routes,
    );
  }
}
