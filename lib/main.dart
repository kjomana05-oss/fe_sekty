import 'package:fe_sekty/ui/screens/home/choose_role/choose_role.dart';
import 'package:fe_sekty/ui/screens/home/drivier/drivier_home/driver_home.dart';
import 'package:fe_sekty/ui/screens/home/drivier/rate_passengers/rate_passengers.dart';
import 'package:fe_sekty/ui/screens/home/notifications/notification_screen.dart';
import 'package:fe_sekty/ui/screens/home/ride_groups/ride_groups.dart';
import 'package:fe_sekty/ui/screens/home/student/book_a_ride/book_a_ride.dart';
import 'package:fe_sekty/ui/screens/home/student/student_home/student_home.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/change_password/change_password.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/create_account/create_account.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/enter_the_code/enter_the_code.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/onboarding/onboarding_screen.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/password_changed/password_changed.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/password_recovery/password_recovery.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/sign_in/sign_in.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.onboardingRouteName,
      routes: {
          AppRoutes.onboardingRouteName:(context)=>OnboardingScreen(),
        AppRoutes.createAccountRouteName:(context)=>CreateAccount(),
        AppRoutes.signInRouteName:(context)=>SignIn(),
        AppRoutes.passwordRecoveryRouteName:(context)=>PasswordRecovery(),
        AppRoutes.enterTheCodeRouteName:(context)=>EnterTheCode(),
        AppRoutes.changePasswordRouteName:(context)=>ChangePassword(),
        AppRoutes.passwordChangedRouteName:(context)=>PasswordChanged(),
        AppRoutes.chooseRoleRouteName:(context)=>ChooseRole(),
        AppRoutes.studentHomeRouteName:(context)=>StudentHome(),
        AppRoutes.driverHomeRouteName:(context)=>DriverHome(),
        AppRoutes.ratePassengerRouteName:(context)=>RatePassengers(),
        AppRoutes.bookRideRouteName:(context)=>BookARide(),
        AppRoutes.rideGroupsRouteName:(context)=>RideGroups(),
        AppRoutes.notificationScreenRouteName:(context)=>NotificationScreen(),
      },
    );
  }
}

