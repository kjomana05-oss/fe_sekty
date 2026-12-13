import 'university.dart';

class UniversityResponse {
  UniversityResponse({
    this.status,
    this.universities,
    this.code,
    this.message,
  });

  UniversityResponse.fromJson(dynamic json) {
    status = json['status'];
    code = json['code'];
    message = json['message'];
    if (json['universities'] != null) {
      universities = [];
      json['universities'].forEach((v) {
        universities?.add(University.fromJson(v));
      });
    }
  }

  String? status;
  List<University>? universities;
  String? code;
  String? message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = status;
    if (universities != null) {
      map['universities'] = universities?.map((v) => v.toJson()).toList();
    }
    // code و message بيرجعوا من الباك في حالة الخطأ (status != "ok")
    map['code'] = code;
    map['message'] = message;
    return map;
  }
}