/// موقع المستخدم كما يظهر في التطبيق.
///
/// [address] هو ما تعرضه الواجهة؛ والإحداثيات اختيارية حتى تظل الواجهة تعمل
/// قبل ربط خدمة موقع / خرائط حقيقية.
class LocationModel {
  final String address;
  final double? latitude;
  final double? longitude;

  const LocationModel({
    required this.address,
    this.latitude,
    this.longitude,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      address: json['address'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  // true لو المكان متحدد بدبوس على الخريطة (عنده lat و lng)
  bool get hasCoordinates => latitude != null && longitude != null;

  Map<String, dynamic> toJson() => {
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
      };

  LocationModel copyWith({
    String? address,
    double? latitude,
    double? longitude,
  }) {
    return LocationModel(
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
