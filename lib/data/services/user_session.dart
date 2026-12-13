import 'package:fe_sekty/utils/helpers/university_directory.dart';

/// بيانات المستخدم الحالي بعد تسجيل الدخول أو إنشاء الحساب.
/// محفوظة في الذاكرة فقط (تُمسح عند إغلاق التطبيق).
/// TODO(backend): حفظ الجلسة/التوكن واسترجاع بيانات المستخدم من الـ API.
abstract final class UserSession {
  // TODO(backend): إضافة توكن الدخول هنا وحفظه بشكل آمن (مثل secure storage)
  // عشان المستخدم يفضل مسجل دخول بعد قفل التطبيق.
  static String? _email; // إيميل المستخدم الجامعي

  /// إيميل المستخدم الحالي، أو `null` لو لم يسجل الدخول.
  static String? get email => _email;

  /// يُستدعى بعد نجاح Sign in أو Create account.
  static void start(String email) => _email = email.trim().toLowerCase();

  /// إنهاء الجلسة (عند تسجيل الخروج).
  static void clear() => _email = null;

  /// اسم جامعة المستخدم من نطاق إيميله، أو `null` لو غير معروفة.
  static String? get universityName => UniversityDirectory.nameForEmail(_email);
}
