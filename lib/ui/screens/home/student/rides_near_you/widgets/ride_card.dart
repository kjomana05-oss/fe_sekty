import 'package:fe_sekty/api/api_manager.dart';
import 'package:fe_sekty/api/model/ride.dart';
import 'package:fe_sekty/api/model/ride_response.dart';
import 'package:fe_sekty/ui/screens/home/student/rides_near_you/widgets/main_error_widget.dart';
import 'package:fe_sekty/ui/screens/home/student/rides_near_you/widgets/main_loading_widget.dart';
import 'package:fe_sekty/ui/screens/home/student/widgets/ride_item_widget.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

class RideCard extends StatefulWidget {
  final String? origin;
  final String? destination;
  final ValueChanged<Ride>? onRideTap;

  const RideCard({
    super.key,
    this.origin,
    this.destination,
    this.onRideTap,
  });

  @override
  State<RideCard> createState() => _RideCardState();
}

class _RideCardState extends State<RideCard> {
  late Future<RidesResponse> _ridesFuture;

  @override
  void initState() {
    super.initState();
    _loadRides();
  }

  void _loadRides() {
    _ridesFuture = ApiManager.getRides(
      origin: widget.origin,
      destination: widget.destination,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    // نفس الهامش الأفقي المتجاوب الخاص بالـ Header (16–28)
    final double horizontalPadding = AppSizes.screenPadding(screenWidth);

    return FutureBuilder<RidesResponse>(
      future: _ridesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MainLoadingWidget();
        } else if (snapshot.hasError) {
          return MainErrorWidget(
            onPressed: () {
              setState(() {
                _loadRides();
              });
            },
            errorMassage: snapshot.error.toString(),
          );
        } else if (snapshot.data?.status != 'ok') {
          return MainErrorWidget(
            errorMassage: snapshot.data?.message ?? 'Failed to load rides',
            onPressed: () {
              setState(() {
                _loadRides();
              });
            },
          );
        } else {
          final List<Ride> ridesList = snapshot.data?.rides ?? [];
          if (ridesList.isEmpty) {
            return const Center(
              child: Text(
                'No rides available right now',
                style: AppStyles.body,
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              AppSizes.spaceM, // مسافة بين العنوان وأول كارت زي التصميم
              horizontalPadding,
              AppSizes.spaceL,
            ),
            itemCount: ridesList.length,
            separatorBuilder: (_, _) =>
            const SizedBox(height: AppSizes.spaceM),
            itemBuilder: (context, index) {
              final Ride currentRide = ridesList[index];
              return RideItemWidget(
                ride: currentRide,
                onTap: () {
                  if (widget.onRideTap != null) {
                    widget.onRideTap!(currentRide);
                  }
                },
              );
            },
          );
        }
      },
    );
  }
}