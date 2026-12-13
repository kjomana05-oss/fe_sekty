/// المصدر الذي يختار السائق أخذ الصورة (JPG / PNG) منه.
enum MediaSource { camera, gallery }

/// ملف اختاره السائق لكنه لم يُرفع بعد.
class PickedMediaFile {
  final String name;
  final String path;

  const PickedMediaFile({required this.name, required this.path});
}

/// يختار الملفات المطلوبة لإعداد "Your car".
///
/// الواجهة تعتمد على هذه الـ interface فقط. لاستخدام picker حقيقي، نفّذ
/// [pick] باستخدام `image_picker` (الكاميرا / المعرض) ومرّره إلى
/// YourCarScreen. يُرجع `null` عندما يلغي المستخدم.
abstract interface class CarMediaPicker {
  Future<PickedMediaFile?> pick(MediaSource source, {required String label});
}

/// picker مؤقت إلى أن تُضاف حزمة picker.
/// يُرجع ملفًا وهميًا مسمى حسب [label] و[source] حتى يمكن اختبار تدفق
/// الواجهة (selected ← uploading ← uploaded) من البداية للنهاية.
class MockCarMediaPicker implements CarMediaPicker {
  const MockCarMediaPicker();

  @override
  Future<PickedMediaFile?> pick(
    MediaSource source, {
    required String label,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300)); // محاكاة زمن فتح الـ picker
    final String name = switch (source) {
      MediaSource.camera => '${label}_camera.jpg',
      MediaSource.gallery => '${label}_gallery.jpg',
    };
    return PickedMediaFile(name: name, path: '/mock/$name');
  }
}
