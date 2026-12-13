import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_router.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

/// تجاوز للتطوير، مثلًا للانتقال مباشرة إلى شاشة معيّنة:
/// flutter run --dart-define=INITIAL_ROUTE=/home
const String _initialRoute = String.fromEnvironment(
  'INITIAL_ROUTE',
  defaultValue: AppRoutes.splashRouteName,
);

void main() {
  final WidgetsBinding binding = WidgetsFlutterBinding.ensureInitialized();
  // إبقاء الـ native splash (الذي يعرض الشعار) على الشاشة بينما يتجهّز
  // التطبيق. SplashScreen يحرّره عندما تصبح الشاشة التالية جاهزة.
  if (_initialRoute == AppRoutes.splashRouteName) {
    FlutterNativeSplash.preserve(widgetsBinding: binding);
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // هذا الـ widget هو جذر التطبيق.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // ألوان الهوية للأسطح، حتى لا تومض انتقالات الصفحات (التي تتلاشى فوق
      // لون السطح) بلون Material الافتراضي القريب من الأبيض.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.darkGreenColor,
          primary: AppColors.darkGreenColor,
          surface: AppColors.beigeBackGroundColor,
        ),
        scaffoldBackgroundColor: AppColors.beigeBackGroundColor,
      ),
      initialRoute: _initialRoute, // الـ splash افتراضيًا
      routes: AppRouter.routes, // جدول كل الـ routes في AppRouter
    );
  }
}