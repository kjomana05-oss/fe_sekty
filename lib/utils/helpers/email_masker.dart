/// يخفي معظم الإيميل عند عرضه، مثلًا:
/// "mohamed.ali6@cu.edu.eg" ← "m•••••6@cu.edu.eg".
abstract final class EmailMasker {
  static const String _dot = '•'; // رمز الإخفاء

  static String mask(String email) {
    final String text = email.trim();
    final int at = text.indexOf('@');
    if (at <= 0) return text; // ليس إيميلًا؛ يُعرض كما هو

    final String local = text.substring(0, at); // الجزء قبل @
    final String domain = text.substring(at); // يحتفظ بالـ '@'
    // اسم قصير جدًا: نُظهر أول حرف فقط.
    if (local.length <= 2) return '${local[0]}${_dot * 3}$domain';

    // أول وآخر حرف يبقيان ظاهرين.
    return '${local[0]}${_dot * 5}${local[local.length - 1]}$domain';
  }
}
