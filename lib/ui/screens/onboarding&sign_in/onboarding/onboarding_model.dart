import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// بيانات صفحة onboarding واحدة (الصورة والعنوان والنص).
class OnboardingModel {
  final String image;
  final String title;
  final String body;

  /// عند تحديده، تكون الصورة رسمة مستقلة تُعرض في المنتصف فوق هذا اللون
  /// بدلًا من أن تملأ المساحة العلوية من الحافة للحافة.
  final Color? backdropColor;

  /// عند تحديده، تظهر شريحة "Arriving in" بهذا الوقت فوق الصورة.
  final String? arrivingIn;

  const OnboardingModel({
    required this.image,
    required this.title,
    required this.body,
    this.backdropColor,
    this.arrivingIn,
  });

  // الصفحات الثلاث بترتيب عرضها
  static const List<OnboardingModel> pages = [
    OnboardingModel(
      image: AppAssets.onboarding_1,
      title: 'Save costs & secure\nyour trip',
      body: 'Share your daily ride with university peers and save easily.',
    ),
    OnboardingModel(
      image: AppAssets.onboarding_2,
      title: 'Secure & full\nverification',
      body:
          'Sign up with your university email, and use smart voice SOS to stay safe all the way.',
      backdropColor: AppColors.beigeBackGroundColor,
    ),
    OnboardingModel(
      image: AppAssets.onboarding_3,
      title: 'Quick & easy arrival',
      body:
          'Track your ride in real time, know your expected arrival time, and skip the traffic and waiting.',
      arrivingIn: '12 min',
    ),
  ];
}
