import 'package:fe_sekty/api/model/ride.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

class RideItemWidget extends StatelessWidget {
  final Ride ride;
  final VoidCallback? onTap;

  const RideItemWidget({
    super.key,
    required this.ride,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isCompact = screenWidth < 360;

    // تجهيز نص الأيام زي "Sun · Tue · Thu"
    final String daysText = (ride.days != null && ride.days!.isNotEmpty)
        ? ride.days!.join(' · ')
        : '';

    // تجهيز نص المقاعد المتبقية
    final int seats = ride.seatsLeft ?? 0;
    final String seatsText = seats == 1 ? '1 seat left' : '$seats seats left';

    return Material(
      color: AppColors.whiteColor,
      borderRadius: BorderRadius.circular(AppSizes.radiusL),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.spaceM),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
            border: Border.all(color: AppColors.beigeTapsColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. الصف العلوي: الأفاتار + اسم السائق والتقييم + السعر
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: isCompact ? 18 : 20,
                    backgroundColor: AppColors.lightGreenColor,
                    child: Text(
                      ride.driverInitials ?? '',
                      maxLines: 1,
                      softWrap: false,
                      style: AppStyles.label.copyWith(
                        color: AppColors.darkGreenColor,
                        fontSize: isCompact ? 11.5 : 12.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceM),

                  // اسم السائق وتفاصيل السيارة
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
                            fontSize: isCompact ? 14 : 15,
                          ),
                        ),
                        const SizedBox(height: AppSizes.spaceXS),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 15,
                              color: AppColors.grayColor,
                            ),
                            const SizedBox(width: AppSizes.spaceXS),
                            Expanded(
                              child: Text(
                                "${ride.rating ?? 0.0} · ${ride.carModel ?? ''}, ${ride.carColor ?? ''}",
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                style: AppStyles.cardSubtitle.copyWith(
                                  fontSize: isCompact ? 11.5 : 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: AppSizes.spaceS),

                  // السعر على اليمين (EGP 50 / your share)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "${ride.currency ?? 'EGP'} ${ride.yourShare ?? 0}",
                        maxLines: 1,
                        softWrap: false,
                        style: AppStyles.cardTitle.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: isCompact ? 14 : 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'your share',
                        maxLines: 1,
                        softWrap: false,
                        style: AppStyles.caption.copyWith(
                          fontSize: isCompact ? 10.5 : 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: AppSizes.spaceM),

              // 2. الصف الأوسط: الموعد + نقطة الركوب
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: AppColors.darkGreenColor,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      ride.timeRange ?? '',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.body.copyWith(
                        color: AppColors.blackColor,
                        fontWeight: FontWeight.w500,
                        fontSize: isCompact ? 11.5 : 12.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceM),
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: AppColors.darkGreenColor,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      ride.pickupPoint ?? '',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.body.copyWith(
                        color: AppColors.blackColor,
                        fontWeight: FontWeight.w500,
                        fontSize: isCompact ? 11.5 : 12.5,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSizes.spaceM),

              // 3. الصف السفلي: الأيام على الشمال + المقاعد المتبقية على اليمين
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (daysText.isNotEmpty)
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreenColor,
                          borderRadius: BorderRadius.circular(AppSizes.radiusL),
                        ),
                        child: Text(
                          daysText,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.caption.copyWith(
                            color: AppColors.darkGreenColor,
                            fontWeight: FontWeight.w600,
                            fontSize: isCompact ? 11 : 11.5,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: AppSizes.spaceS),
                  Text(
                    seatsText,
                    maxLines: 1,
                    softWrap: false,
                    style: AppStyles.caption.copyWith(
                      color: AppColors.blackColor,
                      fontWeight: FontWeight.w600,
                      fontSize: isCompact ? 11.5 : 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}