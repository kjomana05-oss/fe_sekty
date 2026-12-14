import 'package:fe_sekty/utils/helpers/university_directory.dart';

/// بيانات المستخدم الحالي بعد تسجيل الدخول أو إنشاء الحساب.
/// محفوظة في الذاكرة فقط (تُمسح عند إغلاق التطبيق).
abstract final class UserSession {
  // TODO(backend): حفظ التوكن بشكل آمن (مثل flutter_secure_storage)
  // عشان المستخدم يفضل مسجل دخول بعد قفل التطبيق.
  static String? _email; // إيميل المستخدم الجامعي
  static String? _accessToken; // توكن الدخول (Bearer)
  static String? _refreshToken; // لتجديد التوكن لاحقًا
  static String? _universityName; // اسم الجامعة من حساب المستخدم في الباك

  /// إيميل المستخدم الحالي، أو `null` لو لم يسجل الدخول.
  static String? get email => _email;

  static String? get accessToken => _accessToken;
  static String? get refreshToken => _refreshToken;

  /// يُستدعى بعد نجاح Sign in أو Create account.
  static void start(String email) => _email = email.trim().toLowerCase();

  /// يُستدعى بعد ما الباك يرجّع التوكن.
  static void setTokens({required String accessToken, String? refreshToken}) {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  /// اسم الجامعة كما هو في حساب المستخدم (من /profile/me).
  static void setUniversityName(String? name) => _universityName = name;

  /// إنهاء الجلسة (عند تسجيل الخروج).
  static void clear() {
    _email = null;
    _accessToken = null;
    _refreshToken = null;
    _universityName = null;
  }

  /// اسم جامعة المستخدم: من الباك لو متاح، وإلا من نطاق إيميله، أو `null` لو غير معروفة.
  static String? get universityName =>
      _universityName ?? UniversityDirectory.nameForEmail(_email);
}
