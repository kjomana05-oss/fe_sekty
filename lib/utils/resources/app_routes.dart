/// أسماء كل الـ routes في التطبيق في مكان واحد (تُستخدم مع Navigator و AppRouter).
abstract final class AppRoutes{
 static const String splashRouteName="/splash"; // الـ route الأول عند تشغيل التطبيق
 static const String homeRouteName="/home";
 // onboarding وتسجيل الدخول
 static const String onboardingRouteName="/onboarding";
 static const String createAccountRouteName="/create_account";
 static const String signInRouteName="/sign_in";
 static const String passwordRecoveryRouteName="/password_recovery";
 static const String enterTheCodeRouteName="/enter_the_code";
 static const String changePasswordRouteName="/change_password";
 static const String passwordChangedRouteName="/password_changed";
 // شاشات الطالب والسائق
 static const String studentHomeRouteName="/student_home";
 static const String yourCarRouteName="/your_car";
 static const String createRideRouteName="/create_ride";
 static const String ridesNearYouRouteName="/rides_near_you";
 static const String rideGroupsRouteName="/ride_groups";
 static const String notificationScreenRouteName="/notification_screen";
}