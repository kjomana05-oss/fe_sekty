import 'package:fe_sekty/api/model/ride.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

class TripDetailsScreen extends StatelessWidget {
  final Ride ride;
  final String? origin;
  final String? destination;

  const TripDetailsScreen({
    super.key,
    required this.ride,
    this.origin,
    this.destination,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isCompact = screenWidth < 360;
    final double horizontalPadding =
    isCompact ? AppSizes.spaceM : AppSizes.spaceL;

    // تجهيز نص الأيام والمقاعد المتبقية بشكل آمن
    final String daysText = (ride.days != null && ride.days!.isNotEmpty)
        ? ride.days!.join(' · ')
        : 'Flexible days';
    final int seats = ride.seatsLeft ?? 0;
    final String seatsText = seats == 1 ? '1 seat left' : '$seats seats left';

    return Scaffold(
      backgroundColor: AppColors.beigeBackGroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
            const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: Column(
              children: [
                // المحتوى القابل للتمرير بدون أي overflow
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: AppSizes.spaceM,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. الـ Header: زر الرجوع + عنوان Trip details
                        Row(
                          children: [
                            Material(
                              color: AppColors.whiteColor,
                              borderRadius:
                              BorderRadius.circular(AppSizes.radiusM),
                              child: InkWell(
                                onTap: () => Navigator.pop(context),
                                borderRadius:
                                BorderRadius.circular(AppSizes.radiusM),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                        AppSizes.radiusM),
                                    border: Border.all(
                                        color: AppColors.beigeTapsColor),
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
                                'Trip details',
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                style: AppStyles.headline.copyWith(
                                  fontStyle: FontStyle.normal,
                                  fontSize: isCompact ? 20 : 22,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSizes.spaceL),

                        // 2. كارت بيانات السائق والعربية
                        Container(
                          padding: const EdgeInsets.all(AppSizes.spaceM),
                          decoration: BoxDecoration(
                            color: AppColors.whiteColor,
                            borderRadius:
                            BorderRadius.circular(AppSizes.radiusL),
                            border: Border.all(color: AppColors.beigeTapsColor),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: isCompact ? 22 : 25,
                                backgroundColor: AppColors.lightGreenColor,
                                child: Text(
                                  ride.driverInitials ?? '',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: AppStyles.label.copyWith(
                                    color: AppColors.darkGreenColor,
                                    fontSize: isCompact ? 13 : 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSizes.spaceM),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ride.driverName ?? '',
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppStyles.cardTitle.copyWith(
                                        fontSize: isCompact ? 15 : 16,
                                      ),
                                    ),
                                    const SizedBox(height: AppSizes.spaceXS),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 16,
                                          color: AppColors.grayColor,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            "${ride.rating ?? 0.0} · ${ride.carModel ?? ''}, ${ride.carColor ?? ''}",
                                            maxLines: 1,
                                            softWrap: false,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                            AppStyles.cardSubtitle.copyWith(
                                              fontSize: isCompact ? 12 : 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AppSizes.spaceM),

                        // 3. تفاصيل المسار والمواعيد ونقطة الركوب
                        Container(
                          padding: const EdgeInsets.all(AppSizes.spaceM),
                          decoration: BoxDecoration(
                            color: AppColors.whiteColor,
                            borderRadius:
                            BorderRadius.circular(AppSizes.radiusL),
                            border: Border.all(color: AppColors.beigeTapsColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _DetailRow(
                                icon: Icons.route_rounded,
                                label: 'Route',
                                value:
                                "${origin ?? 'Nasr City'} → ${destination ?? 'Cairo University'}",
                                isCompact: isCompact,
                              ),
                              const Divider(
                                height: AppSizes.spaceL,
                                color: AppColors.beigeTapsColor,
                              ),
                              _DetailRow(
                                icon: Icons.access_time_rounded,
                                label: 'Time',
                                value: ride.timeRange ?? '',
                                isCompact: isCompact,
                              ),
                              const Divider(
                                height: AppSizes.spaceL,
                                color: AppColors.beigeTapsColor,
                              ),
                              _DetailRow(
                                icon: Icons.location_on_outlined,
                                label: 'Pickup point',
                                value: ride.pickupPoint ?? '',
                                isCompact: isCompact,
                              ),
                              const Divider(
                                height: AppSizes.spaceL,
                                color: AppColors.beigeTapsColor,
                              ),
                              _DetailRow(
                                icon: Icons.calendar_today_outlined,
                                label: 'Schedule & seats',
                                value: '$daysText · $seatsText',
                                isCompact: isCompact,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 4. الشريط السفلي: التكلفة + زر تأكيد الطلب
                Container(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    AppSizes.spaceM,
                    horizontalPadding,
                    AppSizes.spaceL,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.whiteColor,
                    border: Border(
                      top: BorderSide(color: AppColors.beigeTapsColor),
                    ),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'your share',
                            style: AppStyles.caption.copyWith(
                              fontSize: isCompact ? 11 : 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "${ride.currency ?? 'EGP'} ${ride.yourShare ?? 0}",
                            maxLines: 1,
                            softWrap: false,
                            style: AppStyles.cardTitle.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: isCompact ? 16 : 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: AppSizes.spaceM),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: seats > 0
                                ? () {
                              // TODO: ربط طلب حجز الرحلة مع الـ API لاحقاً
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Request sent to ${ride.driverName ?? 'driver'}',
                                  ),
                                  backgroundColor: AppColors.darkGreenColor,
                                ),
                              );
                            }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.darkGreenColor,
                              foregroundColor: AppColors.whiteColor,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(AppSizes.radiusM),
                              ),
                            ),
                            child: Text(
                              seats > 0 ? 'Request seat' : 'No seats left',
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: AppStyles.label.copyWith(
                                color: AppColors.whiteColor,
                                fontSize: isCompact ? 13.5 : 14.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isCompact;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.darkGreenColor,
        ),
        const SizedBox(width: AppSizes.spaceM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppStyles.caption.copyWith(
                  fontSize: isCompact ? 11 : 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppStyles.body.copyWith(
                  color: AppColors.blackColor,
                  fontWeight: FontWeight.w600,
                  fontSize: isCompact ? 13 : 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}