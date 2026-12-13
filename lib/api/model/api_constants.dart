class ApiConstants {

  // اسم ال server
  // authority => server,s name
  // TODO(backend): حطي هنا الـ host بس من غير https:// ولا / في الآخر (مثال: "api.sekty.com").
  static const String baseUrl = "YOUR_MOCK_BASE_URL";

  // TODO(backend): لو الـ API محتاج مفتاح أو توكن، يتحط في headers الطلبات (مش في الكود)،
  // والتوكن ييجي من UserSession بعد تسجيل الدخول.

  /// `true` = الداتا المؤقتة (mock)، `false` = الـ API الحقيقي.
  /// الافتراضي mock؛ وللتجربة مع الباك من غير تعديل كود:
  /// flutter run --dart-define=USE_MOCK_API=false
  static const bool useMockData =
  bool.fromEnvironment('USE_MOCK_API', defaultValue: true);

  // أقصى وقت لانتظار رد السيرفر قبل ما نعتبر الطلب فشل
  static const Duration requestTimeout = Duration(seconds: 20);
}
