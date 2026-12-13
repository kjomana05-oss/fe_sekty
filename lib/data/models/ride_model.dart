import 'package:fe_sekty/data/models/location_model.dart';

/// يوم واحد من أيام الرحلة مع موعد الالتقاء فيه.
class RideDayModel {
  final DateTime date;

  /// موعد الالتقاء كدقائق بعد منتصف الليل (مثلًا 480 = 8:00 AM).
  final int pickupMinutes;

  const RideDayModel({required this.date, required this.pickupMinutes});

  Map<String, dynamic> toJson() => {
    'date': // بصيغة YYYY-MM-DD
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}',
    'pickup_time': // بصيغة HH:mm (24 ساعة)
        '${(pickupMinutes ~/ 60).toString().padLeft(2, '0')}:'
        '${(pickupMinutes % 60).toString().padLeft(2, '0')}',
  };
}

/// رحلة ينشرها السائق من شاشة "Create a ride".
// TODO(backend): توحيد شكل JSON الرحلة مع api/model/ride.dart (اللي بيعرضه الطالب):
// هنا المفاتيح snake_case (pickup_point) وهناك camelCase (pickupPoint)، فلازم يتفق الفريق على واحد.
class RideModel {
  final String pickupPoint;
  final String destination;
  final int seats;
  final List<RideDayModel> days;

  // المكان الكامل (اسم مقروء + إحداثيات اختيارية من دبوس الخريطة)؛
  // null طالما مفيش خريطة، والنصوص اللي فوق تفضل هي المصدر الأساسي.
  final LocationModel? pickupLocation;
  final LocationModel? destinationLocation;

  const RideModel({
    required this.pickupPoint,
    required this.destination,
    required this.seats,
    required this.days,
    this.pickupLocation,
    this.destinationLocation,
  });

  // TODO(backend): الاتفاق مع الـ backend على أسماء مفاتيح الإحداثيات
  // (pickup_location / destination_location) وهل تكون مطلوبة ولا اختيارية.
  // TODO(backend): شكل الـ payload اللي بيتبعت عند نشر الرحلة حاليًا:
  //   pickup_point / destination  → اسم المكان المقروء (String، دايمًا موجود)
  //   pickup_location / destination_location → { address, latitude, longitude }
  //     (double، بيتبعتوا بس لو السائق اختار دبوس؛ غير كده المفتاح مش موجود)
  //   seats, days → زي ما هم
  Map<String, dynamic> toJson() => {
    'pickup_point': pickupPoint,
    'destination': destination,
    'seats': seats,
    'days': days.map((day) => day.toJson()).toList(),
    // الإحداثيات بتتبعت بس لو الدبوس متحدد فعلًا
    if (pickupLocation?.hasCoordinates ?? false)
      'pickup_location': pickupLocation!.toJson(),
    if (destinationLocation?.hasCoordinates ?? false)
      'destination_location': destinationLocation!.toJson(),
  };
}
