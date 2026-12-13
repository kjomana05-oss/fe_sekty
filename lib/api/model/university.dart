/// id : "1"
/// name : "Cairo University"
/// code : "CU"

class University {
  University({
    this.id,
    this.name,
    this.code,
  });

  University.fromJson(dynamic json) {
    id = json['id']?.toString();
    name = json['name'];
    code = json['code'];
  }

  String? id;
  String? name;
  String? code;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['name'] = name;
    map['code'] = code;
    return map;
  }
}