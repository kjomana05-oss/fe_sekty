/// دوال التحقق من خانات النماذج. كل دالة تُرجع رسالة خطأ، أو `null` إن كانت القيمة صحيحة.
abstract final class Validators {
  static const int carModelMinLength = 2; // أقل طول لموديل السيارة
  static const int carModelMaxLength = 40; // أقصى طول لموديل السيارة

  // حروف (بأي لغة، مثل الإنجليزية أو العربية) وأرقام ومسافات و'-' و'.'.
  static final RegExp _carModelAllowed = RegExp(
    r'^[\p{L}\p{N} .\-]+$',
    unicode: true,
  );
  static final RegExp _hasLetter = RegExp(r'\p{L}', unicode: true); // حرف واحد على الأقل

  /// موديل السيارة، مثل "Hyundai Elantra" و"Kia Cerato 2.0" و"Mercedes C-200".
  static String? carModel(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your car model.'; // فارغ
    if (!_carModelAllowed.hasMatch(text)) {
      return 'Only letters, numbers, spaces, hyphens (-) and dots (.) '
          'are allowed.';
    }
    if (!_hasLetter.hasMatch(text)) {
      return 'Car model must include at least one letter.';
    }
    if (text.length < carModelMinLength) {
      return 'Car model must be at least $carModelMinLength characters.';
    }
    if (text.length > carModelMaxLength) {
      return 'Car model must be $carModelMaxLength characters or fewer.';
    }
    return null;
  }

  static const int locationMinLength = 3; // أقل طول للموقع
  static const int locationMaxLength = 100; // أقصى طول للموقع

  // حروف (بأي لغة) وأرقام ومسافات و',' و'-' و'.' و'/'.
  static final RegExp _locationAllowed = RegExp(
    r'^[\p{L}\p{N} ,.\-/]+$',
    unicode: true,
  );

  /// نقطة الالتقاء أو الوجهة، مثل "Makram Ebeid, Nasr City" و
  /// "Cairo University - Main Gate" و"Building 12/B".
  ///
  /// [fieldName] يُستخدم في الرسائل ("Pickup point" و"Destination").
  /// إذا مُرِّر [otherLocation] فيجب ألا يكون الموقعان نفس المكان.
  static String? location(
    String? value, {
    required String fieldName,
    required String emptyMessage,
    String? otherLocation,
  }) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return emptyMessage;
    if (!_locationAllowed.hasMatch(text)) {
      return 'Only letters, numbers, spaces, commas (,), hyphens (-), '
          'dots (.) and slashes (/) are allowed.';
    }
    if (!_hasLetter.hasMatch(text)) {
      return '$fieldName must include at least one letter.';
    }
    if (text.length < locationMinLength) {
      return '$fieldName must be at least $locationMinLength characters.';
    }
    if (text.length > locationMaxLength) {
      return '$fieldName must be $locationMaxLength characters or fewer.';
    }
    // رفض تطابق نقطة الالتقاء مع الوجهة بعد التوحيد
    if (otherLocation != null &&
        _normalizeLocation(text) == _normalizeLocation(otherLocation)) {
      return 'Pickup point and destination must be different.';
    }
    return null;
  }

  // ─────────────────────────────── Auth ───────────────────────────────

  /// نطاق الإيميل الوحيد المقبول في التسجيل / الدخول / الاستعادة.
  /// يُغيَّر هنا (وهنا فقط) عند تغيّر القاعدة؛ وتحقق الـ backend من إيميل
  /// الجامعة بالـ OTP يجب أن يفحص نفس النطاق.
  static const String universityEmailDomain = 'edu.eg';

  static const int passwordMinLength = 8; // أقل طول لكلمة المرور
  static const int passwordMaxLength = 64; // وهو أيضًا حد الإدخال في الخانة

  /// قاعدة كلمة المرور الجديدة بالكلمات، تظهر تحت/فوق خانات كلمة المرور
  /// (الـ helper في Create account، والعنوان الفرعي في Change password).
  static const String passwordRequirements =
      'At least $passwordMinLength characters, with an uppercase letter, '
      'a lowercase letter and a number.';
  static const int otpLength = 5; // عدد أرقام كود التحقق

  // name@domain.edu.eg — مثل name@cu.edu.eg و ahmed.ali@std.eng.asu.edu.eg
  // - الجزء قبل @: حروف وأرقام و . _ % + -، يبدأ وينتهي بحرف/رقم،
  //   وبدون ".." (يُفحص منفصلًا)
  // - مقطع نطاق أو أكثر (حروف/أرقام/شرطات، بدون شرطة في البداية أو
  //   النهاية) قبل ".edu.eg"
  static final RegExp _universityEmail = RegExp(
    r'^[A-Za-z0-9](?:[A-Za-z0-9._%+\-]*[A-Za-z0-9])?'
    r'@(?:[A-Za-z0-9](?:[A-Za-z0-9\-]*[A-Za-z0-9])?\.)+'
    '${RegExp.escape(universityEmailDomain)}\$',
    caseSensitive: false, // لا فرق بين الحروف الكبيرة والصغيرة
  );

  // مكونات كلمة المرور القوية.
  static final RegExp _hasUppercase = RegExp(r'[A-Z]'); // حرف كبير
  static final RegExp _hasLowercase = RegExp(r'[a-z]'); // حرف صغير
  static final RegExp _hasDigit = RegExp(r'\d'); // رقم

  // موبايل مصري بدون +20: يبدأ بـ 10 أو 11 أو 12 أو 15 + 8 أرقام.
  static final RegExp _egyptianMobile = RegExp(r'^1[0125]\d{8}$');

  static final RegExp _digitsOnly = RegExp(r'^\d+$'); // أرقام فقط

  /// `true` لو كان [email] تابعًا لنطاق جامعي مقبول.
  static bool isUniversityEmail(String email) {
    final String text = email.trim();
    // رفض ".." المتتالية ثم مطابقة الشكل الكامل.
    return !text.contains('..') && _universityEmail.hasMatch(text);
  }

  /// الاسم الأول / الأخير: مطلوب (بعد حذف المسافات الزائدة).
  static String? requiredName(String? value, {required String fieldName}) =>
      (value?.trim() ?? '').isEmpty ? nameRequiredMessage(fieldName) : null;

  /// "Please enter your first name." (تُستخدم أيضًا لقياس حجم نص الخطأ).
  static String nameRequiredMessage(String fieldName) =>
      'Please enter your $fieldName.';

  /// رقم الهاتف المكتوب بعد البادئة الثابتة "+20".
  static String? egyptianPhone(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your phone number.'; // فارغ
    if (!_egyptianMobile.hasMatch(text)) {
      return 'Enter a valid mobile number (10 digits, starts with 10, 11, '
          '12 or 15).';
    }
    return null;
  }

  /// إيميل الجامعة بالشكل name@domain.edu.eg.
  /// تستخدمه كل خانات الإيميل: Create account و Sign in و Password recovery.
  static String? validateUniversityEmail(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your university email.'; // فارغ
    if (!isUniversityEmail(text)) {
      // ليس إيميلًا جامعيًا صحيحًا
      return 'Enter a valid university email (name@domain.$universityEmailDomain).';
    }
    return null;
  }

  /// كلمة مرور جديدة (Create account و Change password): من [passwordMinLength]
  /// إلى [passwordMaxLength] حرفًا، وفيها حرف كبير وحرف صغير ورقم.
  static String? validatePassword(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) return 'Please enter a password.'; // فارغة
    if (text.length < passwordMinLength) {
      // أقصر من الحد الأدنى
      return 'Password must be at least $passwordMinLength characters.';
    }
    if (text.length > passwordMaxLength) return _passwordTooLong; // أطول من المسموح
    // نذكر الناقص فقط، مثل "…include an uppercase letter."
    final List<String> missing = [
      if (!_hasUppercase.hasMatch(text)) 'an uppercase letter',
      if (!_hasLowercase.hasMatch(text)) 'a lowercase letter',
      if (!_hasDigit.hasMatch(text)) 'a number',
    ];
    if (missing.isEmpty) return null; // كلمة المرور قوية
    // ربط الأجزاء الناقصة: "a, b and c".
    final String list = missing.length == 1
        ? missing.first
        : '${missing.sublist(0, missing.length - 1).join(', ')} '
              'and ${missing.last}';
    return 'Password must include $list.';
  }

  /// كلمة المرور في شاشة الدخول: مطلوبة وطولها [passwordMinLength] على الأقل
  /// (الحساب نفسه هو الذي يحدد إن كانت صحيحة).
  static String? signInPassword(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) return 'Please enter your password.';
    if (text.length < passwordMinLength) {
      return 'Password must be at least $passwordMinLength characters.';
    }
    if (text.length > passwordMaxLength) return _passwordTooLong;
    return null;
  }

  // رسالة مشتركة لكلمة المرور الأطول من المسموح.
  static const String _passwordTooLong =
      'Password must be $passwordMaxLength characters or fewer.';

  /// تأكيد كلمة المرور: يجب أن يساوي [original].
  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Please repeat your new password.';
    if (value != original) return "Passwords don't match."; // غير متطابقتين
    return null;
  }

  /// كود التحقق: [otpLength] أرقام بالضبط.
  static String? otp(String? value) {
    final String text = value ?? '';
    if (text.length != otpLength || !_digitsOnly.hasMatch(text)) {
      return 'Please enter the $otpLength-digit code.';
    }
    return null;
  }

  /// لا يفرّق بين الحروف الكبيرة والصغيرة، ويتجاهل المسافات الزائدة وعلامات
  /// الترقيم في النهاية، فيُعتبر "Nasr City" و"nasr  city." نفس المكان.
  static String _normalizeLocation(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'[\s,.\-/]+$'), '');
}
