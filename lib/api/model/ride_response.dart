import 'ride.dart';

class RidesResponse {
  RidesResponse({
    this.status,
    this.originArea,
    this.destinationUniversity,
    this.rides,
    this.code,
    this.message,
  });

  RidesResponse.fromJson(dynamic json) {
    status = json['status'];
    originArea = json['originArea'];
    destinationUniversity = json['destinationUniversity'];
    code = json['code'];
    message = json['message'];
    if (json['rides'] != null) {
      rides = [];
      json['rides'].forEach((v) {
        rides?.add(Ride.fromJson(v));
      });
    }
  }

  String? status;
  String? originArea;
  String? destinationUniversity;
  List<Ride>? rides;
  String? code;
  String? message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = status;
    map['originArea'] = originArea;
    map['destinationUniversity'] = destinationUniversity;
    if (rides != null) {
      map['rides'] = rides?.map((v) => v.toJson()).toList();
    }
    // code و message بيرجعوا من الباك في حالة الخطأ (status != "ok")
    map['code'] = code;
    map['message'] = message;
    return map;
  }
}
