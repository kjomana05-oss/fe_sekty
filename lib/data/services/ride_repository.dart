import 'package:fe_sekty/data/models/ride_model.dart';

/// مسؤول عن نشر الرحلات. شاشة Create Ride تعتمد على هذه الـ interface فقط،
/// لذا يمكن لاحقًا استبدال [MockRideRepository] بتنفيذ الـ backend.
abstract interface class RideRepository {
  Future<void> publishRide(RideModel ride);
}

/// يحاكي النشر إلى أن يتم ربط الـ API الخاص بالرحلات.
class MockRideRepository implements RideRepository {
  const MockRideRepository();

  @override
  Future<void> publishRide(RideModel ride) async {
    // TODO(backend): إرسال ride.toJson() عبر POST إلى endpoint الرحلات.
    // TODO(backend): الطلب محتاج توكن السائق في الـ headers، والرد يرجّع id الرحلة.
    // TODO(backend): لو pickup_location / destination_location مش موجودين، الـ backend
    // يحوّل الاسم لإحداثيات (geocoding)؛ وبعدها يستخدمها لمطابقة الطلاب القريبين
    // من نقطة الانطلاق وعلى نفس المسار للجامعة (route / pickup matching).
    await Future.delayed(const Duration(milliseconds: 900)); // محاكاة زمن استجابة الشبكة
  }
}
