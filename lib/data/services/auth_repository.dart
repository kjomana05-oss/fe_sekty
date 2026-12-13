/// يرميه [AuthRepository] برسالة يمكن عرضها للمستخدم كما هي.
class AuthException implements Exception {
  final String message; // رسالة الخطأ الجاهزة للعرض

  const AuthException(this.message);

  @override
  String toString() => message;
}

/// عمليات الحساب التي تستخدمها شاشات الـ auth (05–10).
/// لاحقًا نستبدل [MockAuthRepository] بـ API client حقيقي؛ والشاشات تعتمد
/// على هذه الـ interface فقط.
abstract interface class AuthRepository {
  // إنشاء حساب جديد.
  Future<void> register({
    required String firstName,
    required String lastName,
    required String phone, // 10 أرقام، بدون +20
    required String email,
    required String password,
  });

  // تسجيل الدخول.
  Future<void> signIn({required String email, required String password});

  /// يرسل كودًا لمرة واحدة إلى [email] لاستعادة كلمة المرور.
  Future<void> sendResetCode(String email);

  /// يتحقق من الكود الذي كتبه المستخدم.
  Future<void> verifyResetCode({required String email, required String code});

  // تعيين كلمة المرور الجديدة.
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
}

/// backend تجريبي: ينتظر لحظة ثم ينجح، حتى تظهر حالات التحميل.
/// أي كود من 5 أرقام مقبول.
class MockAuthRepository implements AuthRepository {
  const MockAuthRepository();

  static const Duration _delay = Duration(milliseconds: 900); // مدة الانتظار

  // TODO(backend): POST /auth/register (+ التحقق من إيميل الجامعة بـ OTP)
  // TODO(backend): register و signIn يرجّعوا توكن الدخول، ويتحفظ في UserSession.
  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    required String password,
  }) => Future<void>.delayed(_delay);

  // TODO(backend): POST /auth/sign-in
  @override
  Future<void> signIn({required String email, required String password}) =>
      Future<void>.delayed(_delay);

  // TODO(backend): POST /auth/password/forgot
  @override
  Future<void> sendResetCode(String email) => Future<void>.delayed(_delay);

  // TODO(backend): POST /auth/password/verify-code
  @override
  Future<void> verifyResetCode({required String email, required String code}) =>
      Future<void>.delayed(_delay);

  // TODO(backend): POST /auth/password/reset
  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => Future<void>.delayed(_delay);
}

/// بيانات تُنقل من "Enter the code" (08) إلى "Change password" (09).
class PasswordResetArgs {
  final String email;
  final String code; // الكود الذي تم التحقق منه

  const PasswordResetArgs({required this.email, required this.code});
}
