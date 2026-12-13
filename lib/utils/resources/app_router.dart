import 'package:fe_sekty/ui/screens/home/drivier/create_ride/create_ride_screen.dart';
import 'package:fe_sekty/ui/screens/home/drivier/your_car/your_car_screen.dart';
import 'package:fe_sekty/ui/screens/home/home_screen/home_screen.dart';
import 'package:fe_sekty/ui/screens/home/notifications/notification_screen.dart';
import 'package:fe_sekty/ui/screens/home/ride_groups/ride_groups.dart';
import 'package:fe_sekty/ui/screens/home/student/rides_near_you/rides_near_you.dart';
import 'package:fe_sekty/ui/screens/home/student/student_home/student_home.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/change_password/change_password.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/create_account/create_account.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/enter_the_code/enter_the_code.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/onboarding/onboarding_screen.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/password_changed/password_changed.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/password_recovery/password_recovery.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/sign_in/sign_in.dart';
import 'package:fe_sekty/ui/screens/splash/splash_screen.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:flutter/material.dart';

/// يربط كل اسم route في [AppRoutes] بالشاشة التي يعرضها.
abstract final class AppRouter {
  static final Map<String, WidgetBuilder> routes = {
    AppRoutes.splashRouteName: (context) => const SplashScreen(), // نقطة البداية
    AppRoutes.homeRouteName: (context) => const HomeScreen(),
    // شاشات onboarding وتسجيل الدخول
    AppRoutes.onboardingRouteName: (context) => const OnboardingScreen(),
    AppRoutes.createAccountRouteName: (context) => const CreateAccount(),
    AppRoutes.signInRouteName: (context) => const SignIn(),
    AppRoutes.passwordRecoveryRouteName: (context) => const PasswordRecovery(),
    AppRoutes.enterTheCodeRouteName: (context) => const EnterTheCode(),
    AppRoutes.changePasswordRouteName: (context) => const ChangePassword(),
    AppRoutes.passwordChangedRouteName: (context) => const PasswordChanged(),
    // شاشات الطالب والسائق والمجموعات
    AppRoutes.studentHomeRouteName: (context) => const StudentHome(),
    AppRoutes.yourCarRouteName: (context) => const YourCarScreen(),
    AppRoutes.createRideRouteName: (context) => const CreateRideScreen(),
    AppRoutes.ridesNearYouRouteName: (context) => const RidesNearYou(),
    AppRoutes.rideGroupsRouteName: (context) => const RideGroups(),
    AppRoutes.notificationScreenRouteName: (context) =>
        const NotificationScreen(),
    // Trip details بتتفتح مباشرةً من كارت الرحلة (MaterialPageRoute) مش بـ route اسمه
  };
}
