/// بيانات السيارة التي يرسلها السائق مرة واحدة قبل أول رحلة.
///
/// حقول الملفات تحمل أي مرجع يُرجعه الـ picker (مسار محلي حاليًا، ورابط/معرّف
/// الملف المرفوع بعد ربط الـ backend).
class CarDetailsModel {
  final String carModel;
  final String? licenseFile;
  final String? carPhotoFile;

  const CarDetailsModel({
    required this.carModel,
    this.licenseFile,
    this.carPhotoFile,
  });

  /// true عندما تكون كل الحقول المطلوبة موجودة.
  bool get isComplete =>
      carModel.trim().isNotEmpty && licenseFile != null && carPhotoFile != null;

  factory CarDetailsModel.fromJson(Map<String, dynamic> json) =>
      CarDetailsModel(
        carModel: json['car_model'] as String? ?? '',
        licenseFile: json['license_file'] as String?,
        carPhotoFile: json['car_photo_file'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'car_model': carModel,
    'license_file': licenseFile,
    'car_photo_file': carPhotoFile,
  };

  CarDetailsModel copyWith({
    String? carModel,
    String? licenseFile,
    String? carPhotoFile,
  }) => CarDetailsModel(
    carModel: carModel ?? this.carModel,
    licenseFile: licenseFile ?? this.licenseFile,
    carPhotoFile: carPhotoFile ?? this.carPhotoFile,
  );
}
