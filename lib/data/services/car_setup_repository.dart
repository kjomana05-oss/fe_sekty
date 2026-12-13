import 'package:fe_sekty/data/models/car_details_model.dart';

/// يرفع ويخزّن إعداد سيارة السائق، ويتذكر ما إذا كان قد اكتمل.
///
/// الشاشات تتعامل مع هذه الـ interface فقط. استبدل [InMemoryCarSetupRepository]
/// بتنفيذ يعتمد على الـ backend لرفع ملفات حقيقية والاحتفاظ بالعلامة بعد
/// إعادة تشغيل التطبيق.
abstract interface class CarSetupRepository {
  Future<bool> isCarSetupCompleted(); // هل أكمل السائق إعداد السيارة؟

  /// يرفع الملف المحلي الموجود في [path] ويُرجع مرجعه البعيد
  /// (رابط أو معرّف الملف) لتخزينه في [CarDetailsModel].
  Future<String> uploadFile(String path);

  Future<void> saveCarDetails(CarDetailsModel details);
}

/// يحاكي الرفع ويحتفظ بإعداد السيارة في الذاكرة طوال جلسة التطبيق الحالية.
/// الحالة static حتى ترى كل الشاشات نفس القيمة؛ وتُمسح عند إعادة تشغيل
/// التطبيق.
class InMemoryCarSetupRepository implements CarSetupRepository {
  const InMemoryCarSetupRepository();

  static CarDetailsModel? _savedDetails;

  @override
  Future<bool> isCarSetupCompleted() async =>
      _savedDetails?.isComplete ?? false;

  @override
  Future<String> uploadFile(String path) async {
    // TODO(backend): رفع multipart إلى الـ endpoint الخاص بالتخزين.
    await Future.delayed(const Duration(milliseconds: 1200));
    return 'https://example.invalid/uploads/${path.split('/').last}';
  }

  @override
  Future<void> saveCarDetails(CarDetailsModel details) async {
    // TODO(backend): إرسال بيانات السيارة بـ POST إلى الـ API.
    await Future.delayed(const Duration(milliseconds: 300));
    _savedDetails = details; // الحفظ في الذاكرة فقط
  }
}
