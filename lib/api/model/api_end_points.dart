class ApiEndPoints {
  // ده اسم ال API
  static const String universitiesApi = "/universities";
  static const String ridesApi = "/rides";

  // طلب الانضمام لرحلة: POST /rides/{rideId}/join
  static String joinRideApi(String rideId) => "$ridesApi/$rideId/join";
}
