import 'package:fe_sekty/api/api_client.dart';
import 'package:fe_sekty/api/model/api_constants.dart';
import 'package:fe_sekty/data/services/user_session.dart';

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

/// الـ repository اللي الشاشات بتستخدمه افتراضيًا: mock أو الـ API حسب USE_MOCK_API.
const AuthRepository defaultAuthRepository =
    ApiConstants.useMockData ? MockAuthRepository() : HttpAuthRepository();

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

/// التنفيذ الحقيقي على الباك (/api/mobile/v1 + /connect/token).
class HttpAuthRepository implements AuthRepository {
  const HttpAuthRepository();

  // أي خطأ من الـ API بيتحول لـ AuthException عشان الشاشات تعرضه زي ما هو.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    required String password,
  }) => _guard(() async {
    await ApiClient.post('/auth/register', body: {
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'email': email,
      'password': password,
    });
    // الحساب بيتفعل على طول، فبندخل بيه عشان ناخد التوكن.
    await _signIn(email, password);
  });

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() => _signIn(email, password));

  Future<void> _signIn(String email, String password) async {
    final dynamic token = await ApiClient.postForm(ApiConstants.tokenUrl, {
      'grant_type': 'password',
      'client_id': ApiConstants.clientId,
      'scope': ApiConstants.scope,
      'username': email.trim(),
      'password': password,
    });
    UserSession.setTokens(
      accessToken: token['access_token'] as String,
      refreshToken: token['refresh_token'] as String?,
    );
    // الجامعة الحقيقية من حساب المستخدم (بدل التخمين من الإيميل).
    final dynamic me = await ApiClient.get('/profile/me');
    UserSession.setUniversityName(me['universityName'] as String?);
  }

  @override
  Future<void> sendResetCode(String email) =>
      _guard(() => ApiClient.post('/auth/password/forgot', body: {'email': email}));

  @override
  Future<void> verifyResetCode({required String email, required String code}) =>
      _guard(() => ApiClient.post('/auth/password/verify-code', body: {'email': email, 'code': code}));

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _guard(() => ApiClient.post('/auth/password/reset', body: {
    'email': email,
    'code': code,
    'newPassword': newPassword,
  }));
}

/// بيانات تُنقل من "Enter the code" (08) إلى "Change password" (09).
class PasswordResetArgs {
  final String email;
  final String code; // الكود الذي تم التحقق منه

  const PasswordResetArgs({required this.email, required this.code});
}
