import 'package:fe_sekty/data/models/location_model.dart';
import 'package:fe_sekty/data/services/user_session.dart';

/// مصدر الأماكن اللي السائق يختار منها بالدبوس في "Create a ride".
// TODO(backend): استبدال MockPlaceService بخدمة حقيقية: خريطة يحط عليها السائق
// دبوس (map pin)، و geocoding / reverse geocoding لتحويل الإحداثيات لاسم مقروء
// (من خدمة خرائط أو من الـ backend)، والدوال هتبقى async في الغالب.
// TODO(backend): إحداثيات بوابات الجامعات تيجي من الـ backend (مع بيانات الجامعة)
// بدل القائمة الثابتة، وأماكن الانطلاق من بحث أماكن (places search).
abstract interface class PlaceService {
  // نقطة الربط الوحيدة: غيّر الـ instance هنا لما الخدمة الحقيقية تجهز
  static const PlaceService instance = MockPlaceService();

  /// أماكن انطلاق مقترحة (مناطق / شوارع / علامات مميزة).
  List<LocationModel> pickupSuggestions();

  /// وجهات مقترحة؛ جامعة المستخدم الحالي أولًا لو معروفة.
  List<LocationModel> destinationSuggestions();
}

/// بيانات تجريبية ثابتة بإحداثيات تقريبية في القاهرة (بدون خريطة حقيقية).
class MockPlaceService implements PlaceService {
  const MockPlaceService();

  // أماكن انطلاق تجريبية
  static const List<LocationModel> _pickups = [
    LocationModel(
      address: 'Makram Ebeid, Nasr City',
      latitude: 30.0596,
      longitude: 31.3410,
    ),
    LocationModel(
      address: 'Abbas El Akkad, Nasr City',
      latitude: 30.0566,
      longitude: 31.3301,
    ),
    LocationModel(
      address: 'Heliopolis, Korba',
      latitude: 30.0911,
      longitude: 31.3225,
    ),
    LocationModel(
      address: 'Maadi, Road 9',
      latitude: 29.9602,
      longitude: 31.2569,
    ),
    LocationModel(
      address: 'Dokki, Mesaha Square',
      latitude: 30.0384,
      longitude: 31.2105,
    ),
  ];

  // جامعات تجريبية (البوابة الرئيسية لكل جامعة)
  static const List<LocationModel> _universities = [
    LocationModel(
      address: 'Cairo University, Main Gate',
      latitude: 30.0260,
      longitude: 31.2085,
    ),
    LocationModel(
      address: 'Ain Shams University, Main Gate',
      latitude: 30.0770,
      longitude: 31.2850,
    ),
    LocationModel(
      address: 'Helwan University, Main Gate',
      latitude: 29.8667,
      longitude: 31.3150,
    ),
    LocationModel(
      address: 'German University in Cairo, Main Gate',
      latitude: 29.9865,
      longitude: 31.4413,
    ),
  ];

  @override
  List<LocationModel> pickupSuggestions() => _pickups;

  @override
  List<LocationModel> destinationSuggestions() {
    // نرتّب جامعة المستخدم (من إيميله) في أول القائمة
    final String? university = UserSession.universityName;
    if (university == null) return _universities;
    return [
      ..._universities.where((p) => p.address.startsWith(university)),
      ..._universities.where((p) => !p.address.startsWith(university)),
    ];
  }
}
