import 'package:fe_sekty/utils/helpers/validators.dart';

/// يحدد اسم الجامعة من نطاق الإيميل الجامعي.
/// مثال: name@cu.edu.eg ← "Cairo University"،
/// و ahmed@std.eng.asu.edu.eg ← "Ain Shams University".
abstract final class UniversityDirectory {
  // كود الجامعة (المقطع الذي يسبق ".edu.eg" مباشرة) ← اسمها كما يظهر في الرحلات.
  // TODO(backend): استبدال هذه القائمة ببيانات الجامعة القادمة من حساب المستخدم.
  static const Map<String, String> _namesByCode = {
    'cu': 'Cairo University',
    'asu': 'Ain Shams University',
    'azhar': 'Al-Azhar University',
    'helwan': 'Helwan University',
    'guc': 'German University in Cairo',
    'bue': 'British University in Egypt',
  };

  /// اسم الجامعة لإيميل [email]، أو `null` لو الإيميل غير جامعي أو الجامعة غير معروفة.
  static String? nameForEmail(String? email) {
    final String text = (email ?? '').trim().toLowerCase();
    if (!Validators.isUniversityEmail(text)) return null; // ليس إيميلًا جامعيًا

    // النطاق بعد @ بدون ".edu.eg"، ثم آخر مقطع فيه هو كود الجامعة.
    final String domain = text.substring(text.indexOf('@') + 1);
    final String withoutSuffix = domain.substring(
      0,
      domain.length - '.${Validators.universityEmailDomain}'.length,
    );
    final String code = withoutSuffix.split('.').last;
    return _namesByCode[code];
  }
}
