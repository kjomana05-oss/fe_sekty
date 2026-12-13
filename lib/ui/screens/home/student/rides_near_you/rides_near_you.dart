import 'package:fe_sekty/api/model/ride.dart';
import 'package:fe_sekty/data/services/user_session.dart';
import 'package:fe_sekty/ui/reusable_widget/app_bottom_nav_bar.dart';
import 'package:fe_sekty/ui/reusable_widget/screen_header.dart';
import 'package:fe_sekty/ui/screens/home/student/rides_near_you/widgets/ride_card.dart';
import 'package:fe_sekty/ui/screens/home/student/trip_details/trip_details_screen.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';

class RidesNearYou extends StatelessWidget {
  final String? origin;
  final String? destination;
  final ValueChanged<Ride>? onRideSelected;

  const RidesNearYou({
    super.key,
    this.origin,
    this.destination,
    this.onRideSelected,
  });

  // التنقل بين التابات في شريط التنقل السفلي
  void _onTabSelected(BuildContext context, AppTab tab) {
    switch (tab) {
      case AppTab.home:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.homeRouteName,
              (route) => false,
        );
      case AppTab.ride:
        break;
      case AppTab.group:
        Navigator.pushNamed(context, AppRoutes.rideGroupsRouteName);
      case AppTab.profile:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);
    final double screenWidth = screenSize.width;
    // نفس الهامش الأفقي المتجاوب المستخدم في باقي الشاشات (16–28)
    final double horizontalPadding = AppSizes.screenPadding(screenWidth);
    // الرحلات تُعرض مفلترة مباشرة على جامعة المستخدم الحالي (من إيميله الجامعي)
    // TODO(backend): الجامعة هنا مستنتجة من الإيميل؛ بعد ربط الـ API تيجي من حساب المستخدم.
    final String? university = destination ?? UserSession.universityName;

    return Scaffold(
      backgroundColor: AppColors.beigeBackGroundColor,
      bottomNavigationBar: AppBottomNavBar(
        currentTab: AppTab.ride,
        onTabSelected: (tab) => _onTabSelected(context, tab),
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSizes.spaceL),

                // 1. الـ Header: زر الرجوع + عنوان Rides near you
                // (نفس ScreenHeader المستخدم في باقي الشاشات: عنوان مائل يتناسب مع عرض الشاشة)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: const ScreenHeader(title: 'Rides near you'),
                ),

                const SizedBox(height: AppSizes.spaceS),

                // 2. قائمة الرحلات وفتح شاشة تفاصيل الرحلة عند الضغط
                Expanded(
                  child: RideCard(
                    origin: origin,
                    destination: university, // فلترة على جامعة المستخدم
                    onRideTap: (selectedRide) {
                      if (onRideSelected != null) {
                        onRideSelected!(selectedRide);
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TripDetailsScreen(
                              ride: selectedRide,
                              origin: origin,
                              destination: university,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}