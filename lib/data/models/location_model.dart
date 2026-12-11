/// A user's location as shown in the app.
///
/// [address] is what the UI displays; the coordinates are optional so the UI
/// keeps working before a real location / maps service is connected.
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
