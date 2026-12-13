import 'package:fe_sekty/api/model/ride.dart';
import 'package:fe_sekty/ui/reusable_widget/app_bottom_nav_bar.dart';
import 'package:fe_sekty/ui/screens/home/student/rides_near_you/sources/ride_card.dart';
import 'package:fe_sekty/ui/screens/home/student/student_home/trip_details_screen.dart';
import 'package:fe_sekty/ui/screens/home/student/student_home/where.to.screen.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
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
    final double horizontalPadding =
    screenWidth < 360 ? AppSizes.spaceM : AppSizes.spaceL;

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
                const SizedBox(height: AppSizes.spaceM),

                // 1. الـ Header: زر الرجوع + عنوان Rides near you
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Row(
                    children: [
                      Material(
                        color: AppColors.whiteColor,
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                          child: Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(AppSizes.radiusM),
                              border: Border.all(color: AppColors.beigeTapsColor),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              size: 20,
                              color: AppColors.blackColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.spaceM),
                      Expanded(
                        child: Text(
                          'Rides near you',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.headline.copyWith(
                            fontStyle: FontStyle.normal,
                            fontSize: screenWidth < 360 ? 20 : 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.spaceM),

                // 2. شريط المسار (Nasr City → Cairo University) وفتح شاشة WhereToScreen
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Material(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const WhereToScreen(),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceM,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                          border: Border.all(color: AppColors.beigeTapsColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: AppColors.grayColor,
                            ),
                            const SizedBox(width: AppSizes.spaceS),
                            Expanded(
                              child: Text(
                                "${origin ?? 'Nasr City'} → ${destination ?? 'Cairo University'}",
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                style: AppStyles.label.copyWith(
                                  fontSize: screenWidth < 360 ? 12.5 : 13.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.spaceXS),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: AppColors.grayColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: AppSizes.spaceS),

                // 3. قائمة الرحلات وفتح شاشة تفاصيل الرحلة عند الضغط
                Expanded(
                  child: RideCard(
                    origin: origin,
                    destination: destination,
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
                              destination: destination,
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