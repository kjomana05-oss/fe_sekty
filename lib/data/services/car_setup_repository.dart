import 'dart:io';
import 'dart:typed_data';

import 'package:fe_sekty/api/api_client.dart';
import 'package:fe_sekty/api/model/api_constants.dart';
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

/// الـ repository الافتراضي: في الذاكرة أو الـ API حسب USE_MOCK_API.
const CarSetupRepository defaultCarSetupRepository =
    ApiConstants.useMockData ? InMemoryCarSetupRepository() : HttpCarSetupRepository();

/// التنفيذ الحقيقي: POST /files لرفع الملفات، و GET/POST /driver/car.
/// الحفظ بيعمل طلب "سائق" يراجعه الأدمن من الداشبورد قبل ما السائق ينشر رحلات.
class HttpCarSetupRepository implements CarSetupRepository {
  const HttpCarSetupRepository();

  // صورة PNG صغيرة (1x1) تُرفع بدل الملف لو الـ picker لسه تجريبي ومفيش ملف حقيقي على الجهاز.
  static final Uint8List _placeholderPng = Uint8List.fromList(const [
    137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0,
    31, 21, 196, 137, 0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 248, 255, 255, 63, 0, 5, 254, 2, 254,
    167, 53, 129, 132, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130,
  ]);

  @override
  Future<bool> isCarSetupCompleted() async {
    final dynamic car = await ApiClient.get('/driver/car');
    return car['is_complete'] == true;
  }

  @override
  Future<String> uploadFile(String path) async {
    final File file = File(path);
    final String name = path.split('/').last;
    // TODO(backend): لما الـ picker الحقيقي (كاميرا/معرض) يتركب، الملف هيكون موجود دايمًا.
    final bool exists = await file.exists();
    final List<int> bytes = exists ? await file.readAsBytes() : _placeholderPng;
    final String fileName = exists ? name : '${name.split('.').first}.png';
    final dynamic uploaded = await ApiClient.upload('/files', fileName: fileName, bytes: bytes);
    return uploaded['id'] as String; // المرجع اللي بيتحفظ في license_file / car_photo_file
  }

  @override
  Future<void> saveCarDetails(CarDetailsModel details) async {
    await ApiClient.post('/driver/car', body: details.toJson());
  }
}
