import 'package:fe_sekty/data/models/location_model.dart';

/// مصدر الموقع الحالي للمستخدم.
///
/// الواجهة تعتمد على هذه الـ interface فقط. لربط backend حقيقي أو مزوّد GPS،
/// نفّذها (مثل `ApiLocationService`) ومرّر الـ instance إلى
/// `HomeScreen(locationService: ...)`؛ دون الحاجة لتغيير أي كود في الواجهة.
abstract interface class LocationService {
  /// يُرجع الموقع الحالي للمستخدم. ارمِ استثناءً عند الفشل؛ فتعرض الواجهة
  /// رسالة خطأ وتحتفظ بآخر موقع معروف.
  Future<LocationModel> getCurrentLocation();
}

/// تنفيذ مؤقت يُستخدم إلى أن تجهز الخدمة الحقيقية.
class MockLocationService implements LocationService {
  const MockLocationService();

  @override
  Future<LocationModel> getCurrentLocation() async {
    // يحاكي تأخير الشبكة حتى تظهر حالة التحميل.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return const LocationModel(
      address: 'Abbas El Akkad, Nasr City',
      latitude: 30.0596,
      longitude: 31.3389,
    );
  }
}
