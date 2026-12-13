import 'package:fe_sekty/api/api_manager.dart';
import 'package:fe_sekty/api/model/ride.dart';
import 'package:fe_sekty/data/services/cost_share_service.dart';
import 'package:fe_sekty/ui/reusable_widget/loading_button.dart';
import 'package:fe_sekty/ui/reusable_widget/screen_header.dart';
import 'package:fe_sekty/ui/screens/home/student/widgets/ride_item_widget.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

class TripDetailsScreen extends StatefulWidget {
  final Ride ride;
  final String? origin; // بديل لنقطة الركوب لو الرحلة مفيهاش pickupPoint
  final String? destination; // بديل لنقطة النزول لو الرحلة مفيهاش dropoffPoint

  const TripDetailsScreen({
    super.key,
    required this.ride,
    this.origin,
    this.destination,
  });

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen> {
  bool _isJoining = false; // جاري إرسال طلب الانضمام للرحلة

  // إرسال طلب الانضمام للرحلة ثم عرض رسالة النتيجة
  Future<void> _joinRide() async {
    final Ride ride = widget.ride;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _isJoining = true);
    try {
      await ApiManager.requestToJoinRide(rideId: ride.id ?? '');
      messenger.showSnackBar(
        SnackBar(
          content: Text('Request sent to ${ride.driverName ?? 'driver'}'),
          backgroundColor: AppColors.darkGreenColor,
        ),
      );
    } catch (error) {
      // فشل الطلب (مثلًا مفيش نت): نعرض الخطأ ونسيب الزر يشتغل تاني
      messenger.showSnackBar(
        SnackBar(
          // من غير كلمة "Exception:" اللي Dart بيحطها في الأول
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.redColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Ride ride = widget.ride;
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double horizontalPadding = AppSizes.screenPadding(screenWidth);
    // أحجام الخطوط بتتناسب مع عرض الشاشة (بحدود)
    double size(double base) =>
        AppSizes.scaled(screenWidth, base, min: 0.88, max: 1.08);

    // تجهيز نص الأيام والمقاعد المتبقية بشكل آمن
    final String daysText = (ride.days != null && ride.days!.isNotEmpty)
        ? ride.days!.join(' · ')
        : 'Flexible days';
    final int seats = ride.seatsLeft ?? 0;

    // سطر التقييم وعدد الرحلات زي "★ 4.8 · 112 rides"
    final String ratingText = '★ ${ride.rating ?? 0.0}'
        '${ride.ridesCount == null ? '' : ' · ${ride.ridesCount} rides'}';
    // سطر العربية زي "Hyundai Elantra · White · ABC 1234"
    final String carText = [ride.carModel, ride.carColor, ride.plateNumber]
        .where((part) => part != null && part.isNotEmpty)
        .join(' · ');
    // تقسيم التكلفة محسوب في CostShareService (مش في الـ UI)، فتغيير طريقة الحساب مش بيلمس الشاشة
    final CostShare costShare = CostShareService.instance.forRide(ride);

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
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      AppSizes.spaceL,
                      horizontalPadding,
                      AppSizes.spaceM,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. الـ Header: زر الرجوع + عنوان Trip details
                        const ScreenHeader(title: 'Trip details'),

                        const SizedBox(height: AppSizes.spaceL),

                        // 2. كارت بيانات السائق والعربية
                        _SectionCard(
                          child: Row(
                            children: [
                              DriverAvatar(
                                initials: ride.driverInitials ?? '',
                                diameter: size(46),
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
                                        fontSize: size(16),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      ratingText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppStyles.cardSubtitle.copyWith(
                                        fontSize: size(11.5),
                                      ),
                                    ),
                                    if (carText.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        carText,
                                        maxLines: 2, // سطرين في الشاشات الصغيرة عشان رقم العربية يبان

                                        overflow: TextOverflow.ellipsis,
                                        style: AppStyles.cardSubtitle.copyWith(
                                          color: AppColors.blackColor,
                                          fontSize: size(11.5),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AppSizes.spaceM),

                        // 3. تفاصيل المسار والمواعيد ونقطة الركوب
                        _SectionCard(
                          child: _RouteDetails(
                            pickupPoint:
                            ride.pickupPoint ?? widget.origin ?? '',
                            pickupTime: ride.pickupTime ?? '',
                            dropoffPoint:
                            ride.dropoffPoint ?? widget.destination ?? '',
                            daysText: daysText,
                            size: size,
                          ),
                        ),

                        const SizedBox(height: AppSizes.spaceM),

                        // 4. كارت تقسيم التكلفة (Cost share)
                        _SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Cost share',
                                style: AppStyles.cardTitle.copyWith(
                                  fontSize: size(15),
                                ),
                              ),
                              const SizedBox(height: AppSizes.spaceM),
                              _CostRow(
                                label: 'Trip cost',
                                value: costShare.format(costShare.totalTripCost),
                                fontSize: size(13),
                              ),
                              // السطر ده بيظهر بس لو الباك بعت عدد المشاركين
                              if (ride.participantsCount != null) ...[
                                const SizedBox(height: AppSizes.spaceS),
                                _CostRow(
                                  // النص والعدد من نفس الحساب عشان يفضلوا متطابقين مع النصيب
                                  label: costShare.sharedByText,
                                  value: '${costShare.participantsCount} people',
                                  fontSize: size(13),
                                ),
                              ],
                              const Divider(
                                height: AppSizes.spaceXL,
                                thickness: 1,
                                color: AppColors.beigeTapsColor,
                              ),
                              _CostRow(
                                label: 'Your share',
                                value: costShare.format(costShare.yourShare),
                                fontSize: size(13.5),
                                isBold: true,
                              ),
                              // ملاحظة إن ده مش أجرة تاكسي (لو موجودة)
                              if ((ride.costNote ?? '').isNotEmpty) ...[
                                const SizedBox(height: AppSizes.spaceM),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSizes.spaceM,
                                    vertical: AppSizes.spaceS + 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGreenColor,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusS,
                                    ),
                                  ),
                                  child: Text(
                                    ride.costNote!,
                                    style: AppStyles.body.copyWith(
                                      color: AppColors.darkGreenColor,
                                      height: 1.45,
                                      fontSize: size(11.5),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 5. زر الانضمام للرحلة ثابت تحت (بيتقفل لو مفيش مقاعد)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    AppSizes.spaceS,
                    horizontalPadding,
                    AppSizes.spaceL,
                  ),
                  child: _isJoining
                      ? const LoadingButton(label: 'Sending request…')
                      : SizedBox(
                    width: double.infinity, // الزر بعرض الشاشة كلها زي التصميم
                    height: 52,
                    child: ElevatedButton(
                      onPressed: seats > 0 ? _joinRide : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkGreenColor,
                        foregroundColor: AppColors.whiteColor,
                        disabledBackgroundColor:
                        AppColors.beigeTapsColor,
                        disabledForegroundColor: AppColors.grayColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        seats > 0 ? 'Join this ride' : 'No seats left',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.label.copyWith(
                          color: seats > 0
                              ? AppColors.whiteColor
                              : AppColors.grayColor,
                          fontWeight: FontWeight.w600,
                          fontSize: size(14.5),
                        ),
                      ),
                    ),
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

/// كارت أبيض بحواف دائرية وإطار بيج (نفس شكل كروت التصميم).
class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.spaceM + 2),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusM + 2),
        border: Border.all(
          color: AppColors.beigeTapsColor.withValues(alpha: 0.7),
        ),
      ),
      child: child,
    );
  }
}

/// المسار: دائرة مفرغة للركوب ← خط منقط ← نقطة ممتلئة للنزول،
/// وبجانبها Pickup و Drop-off وميعاد الركوب، وتحتها شارة الأيام.
class _RouteDetails extends StatelessWidget {
  final String pickupPoint;
  final String pickupTime;
  final String dropoffPoint;
  final String daysText;
  final double Function(double base) size;

  const _RouteDetails({
    required this.pickupPoint,
    required this.pickupTime,
    required this.dropoffPoint,
    required this.daysText,
    required this.size,
  });

  static const double _markerColumnWidth = 12; // عرض عمود الدوائر والخط
  static const double _gap = AppSizes.spaceM; // المسافة بين الخط والنصوص

  @override
  Widget build(BuildContext context) {
    final TextStyle labelStyle = AppStyles.caption.copyWith(
      fontSize: size(11),
    );
    final TextStyle placeStyle = AppStyles.label.copyWith(
      fontSize: size(14),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // الركوب: الدائرة المفرغة والخط المنقط بيمتدوا لحد سطر النزول
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: _markerColumnWidth,
                child: Column(
                  children: [
                    const SizedBox(height: 3),
                    Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.darkGreenColor,
                          width: 1.6,
                        ),
                      ),
                    ),
                    const Expanded(child: _DottedLine()),
                  ],
                ),
              ),
              const SizedBox(width: _gap),
              Expanded(
                child: Padding(
                  // مسافة بين الركوب والنزول
                  padding: const EdgeInsets.only(bottom: AppSizes.spaceL),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pickup', style: labelStyle),
                            const SizedBox(height: 2),
                            Text(pickupPoint, style: placeStyle),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSizes.spaceS),
                      // ميعاد الركوب على اليمين
                      Text(
                        pickupTime,
                        maxLines: 1,
                        softWrap: false,
                        style: AppStyles.cardTitle.copyWith(
                          color: AppColors.darkGreenColor,
                          fontWeight: FontWeight.w800,
                          fontSize: size(16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // النزول: النقطة الممتلئة على مستوى كلمة Drop-off
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: _markerColumnWidth,
              child: Column(
                children: [
                  const SizedBox(height: 2),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.darkGreenColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: _gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Drop-off', style: labelStyle),
                  const SizedBox(height: 2),
                  Text(dropoffPoint, style: placeStyle),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSizes.spaceM + 2),

        // شارة الأيام تحت النصوص (بمحاذاة عمود النصوص)
        Padding(
          padding: const EdgeInsets.only(left: _markerColumnWidth + _gap),
          child: DaysChip(text: daysText, fontSize: size(10.5)),
        ),
      ],
    );
  }
}

/// خط رأسي منقط بين دائرة الركوب ونقطة النزول.
class _DottedLine extends StatelessWidget {
  const _DottedLine();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DottedLinePainter(),
      // الارتفاع بيتحدد من الـ Expanded اللي حواليه
      child: const SizedBox(width: 2),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.darkGreenColor
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    const double dash = 2.5; // طول الشرطة
    const double space = 3; // المسافة بين الشرط
    final double x = size.width / 2;
    // نرسم شرط صغيرة من فوق لتحت بطول المساحة المتاحة
    for (double y = 3; y < size.height - 2; y += dash + space) {
      canvas.drawLine(Offset(x, y), Offset(x, y + dash), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// سطر في كارت التكلفة: اسم على الشمال وقيمة على اليمين.
class _CostRow extends StatelessWidget {
  final String label;
  final String value;
  final double fontSize;
  final bool isBold; // سطر "Your share" بخط عريض

  const _CostRow({
    required this.label,
    required this.value,
    required this.fontSize,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppStyles.body.copyWith(
      color: AppColors.blackColor,
      height: 1.3,
      fontSize: fontSize,
      fontWeight: isBold ? FontWeight.w800 : FontWeight.w400,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: style)),
        const SizedBox(width: AppSizes.spaceM),
        Text(value, style: style),
      ],
    );
  }
}
