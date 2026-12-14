class ApiConstants {

  // عنوان الـ API الكامل (بروتوكول + host + port + المسار)، من غير / في الآخر.
  // الافتراضي: الباك اللوكال من الـ Android emulator (10.0.2.2 = localhost بتاع الكمبيوتر).
  // للتغيير من غير تعديل كود:
  // flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://10.0.2.2:5000/api/mobile/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api/mobile/v1',
  );

  // سيرفر تسجيل الدخول (OpenIddict) على نفس الـ host: POST /connect/token
  static Uri get tokenUrl => Uri.parse(baseUrl).replace(path: '/connect/token', query: null);

  // الـ client اللي متسجل في الباك للموبايل (public client، من غير secret).
  static const String clientId = 'FeSekty_Mobile';
  static const String scope = 'offline_access FeSekty';

  /// `true` = الداتا المؤقتة (mock)، `false` = الـ API الحقيقي.
  /// الافتراضي mock؛ وللتجربة مع الباك من غير تعديل كود:
  /// flutter run --dart-define=USE_MOCK_API=false
  static const bool useMockData =
  bool.fromEnvironment('USE_MOCK_API', defaultValue: true);

  // أقصى وقت لانتظار رد السيرفر قبل ما نعتبر الطلب فشل
  static const Duration requestTimeout = Duration(seconds: 20);
}
