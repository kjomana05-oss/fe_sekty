import 'package:fe_sekty/api/model/ride.dart';
import 'package:fe_sekty/data/services/cost_share_service.dart';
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

  // نصف قطر الكارت والـ padding الداخلي زي التصميم
  static const double _radius = AppSizes.radiusM + 2;
  static const double _padding = AppSizes.spaceM + 2;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    // أحجام الخطوط والأيقونات بتتناسب مع عرض الشاشة (بحدود عشان متكبرش أوي)
    double size(double base) =>
        AppSizes.scaled(screenWidth, base, min: 0.88, max: 1.08);

    // تجهيز نص الأيام زي "Sun · Tue · Thu"
    final String daysText = (ride.days != null && ride.days!.isNotEmpty)
        ? ride.days!.join(' · ')
        : '';

    // نصيب الراكب محسوب في CostShareService (مش في الـ UI)
    final CostShare costShare = CostShareService.instance.forRide(ride);

    // تجهيز نص المقاعد المتبقية
    final int seats = ride.seatsLeft ?? 0;
    final String seatsText = seats == 1 ? '1 seat left' : '$seats seats left';

    // نص التقييم والعربية زي "★ 4.8 · Hyundai Elantra, White"
    final String carText = [ride.carModel, ride.carColor]
        .where((part) => part != null && part.isNotEmpty)
        .join(', ');
    final String ratingText = '★ ${ride.rating ?? 0.0}'
        '${carText.isEmpty ? '' : ' · $carText'}';

    // ستايل سطر الموعد ونقطة الركوب
    final TextStyle infoStyle = AppStyles.body.copyWith(
      color: AppColors.blackColor,
      fontWeight: FontWeight.w500,
      height: 1.2,
      fontSize: size(12.5),
    );

    return Material(
      color: AppColors.whiteColor,
      borderRadius: BorderRadius.circular(_radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_radius),
        child: Container(
          padding: const EdgeInsets.all(_padding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(
              color: AppColors.beigeTapsColor.withValues(alpha: 0.7),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. الصف العلوي: الأفاتار + اسم السائق والتقييم + السعر
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  DriverAvatar(
                    initials: ride.driverInitials ?? '',
                    diameter: size(42),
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
                            fontSize: size(15),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ratingText,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.cardSubtitle.copyWith(
                            fontSize: size(11.5),
                          ),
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
                        costShare.format(costShare.yourShare),
                        maxLines: 1,
                        softWrap: false,
                        style: AppStyles.cardTitle.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: size(16),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'your share',
                        maxLines: 1,
                        softWrap: false,
                        style: AppStyles.caption.copyWith(
                          fontSize: size(10.5),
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
                  Icon(
                    Icons.access_time,
                    size: size(16),
                    color: AppColors.darkGreenColor,
                  ),
                  const SizedBox(width: 6),
                  // الموعد بياخد عرضه كامل (أهم من اسم المكان)، والمكان هو اللي بيتقص لو المساحة ضيقة
                  // ميعاد التحرك بس (من غير ميعاد الوصول)، زي "7:45 AM"
                  Text(
                    ride.pickupTime ?? '',
                    maxLines: 1,
                    softWrap: false,
                    style: infoStyle,
                  ),
                  // فاصل رأسي رفيع بين الموعد ونقطة الركوب زي التصميم
                  Container(
                    width: 1,
                    height: size(14),
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceS + 2,
                    ),
                    color: AppColors.beigeTapsColor,
                  ),
                  Icon(
                    Icons.location_on_outlined,
                    size: size(16),
                    color: AppColors.darkGreenColor,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      ride.pickupPoint ?? '',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: infoStyle,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSizes.spaceM),

              // 3. الصف السفلي: الأيام على الشمال + المقاعد المتبقية على اليمين
              Row(
                children: [
                  // الشارة بتاخد المساحة الفاضية كلها عشان المقاعد تفضل على أقصى اليمين
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: daysText.isEmpty
                          ? const SizedBox.shrink()
                          : DaysChip(text: daysText, fontSize: size(10.5)),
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
                      fontSize: size(12),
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

/// دائرة الأحرف الأولى لاسم السائق (مستخدمة في كارت الرحلة وشاشة Trip details).
class DriverAvatar extends StatelessWidget {
  final String initials;
  final double diameter;

  const DriverAvatar({super.key, required this.initials, required this.diameter});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        // بيج فاتح زي التصميم
        color: AppColors.beigeTapsColor.withValues(alpha: 0.6),
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        maxLines: 1,
        softWrap: false,
        style: AppStyles.label.copyWith(
          color: AppColors.darkGreenColor,
          fontWeight: FontWeight.w800,
          fontSize: diameter * 0.3, // حجم الأحرف بيتناسب مع حجم الدائرة
        ),
      ),
    );
  }
}

/// شارة الأيام الخضراء زي "Sun · Tue · Thu".
class DaysChip extends StatelessWidget {
  final String text;
  final double fontSize;

  const DaysChip({super.key, required this.text, this.fontSize = 10.5});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.lightGreenColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: AppStyles.caption.copyWith(
          color: AppColors.darkGreenColor,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
        ),
      ),
    );
  }
}
