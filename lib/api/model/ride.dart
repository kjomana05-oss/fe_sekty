/// id : "ride_101"
/// driverName : "Karim S."
/// driverInitials : "KS"
/// rating : 4.8
/// ridesCount : 112
/// carModel : "Hyundai Elantra"
/// carColor : "White"
/// plateNumber : "ABC 1234"
/// pickupPoint : "Makram Ebeid"
/// pickupTime : "7:45 AM"
/// timeRange : "7:45 – 8:30 AM"
/// dropoffPoint : "Cairo University, Main Gate"
/// days : ["Sun", "Tue", "Thu"]
/// seatsLeft : 2
/// currency : "EGP"
/// yourShare : 50
/// totalTripCost : 200
/// participantsCount : 4
/// sharedByText : "Shared by driver + 3 riders"
/// costNote : "Not a taxi fare. The driver pays a share too, so more riders means a lower share for everyone."

// TODO(backend): توحيد شكل JSON الرحلة مع data/models/ride_model.dart (اللي بينشره السائق):
// هنا المفاتيح camelCase (pickupPoint) وهناك snake_case (pickup_point)، فلازم يتفق الفريق على واحد.
class Ride {
  Ride({
    this.id,
    this.driverName,
    this.driverInitials,
    this.rating,
    this.ridesCount,
    this.carModel,
    this.carColor,
    this.plateNumber,
    this.pickupPoint,
    this.pickupTime,
    this.timeRange,
    this.dropoffPoint,
    this.days,
    this.seatsLeft,
    this.currency,
    this.yourShare,
    this.totalTripCost,
    this.participantsCount,
    this.sharedByText,
    this.costNote,
  });

  Ride.fromJson(dynamic json) {
    id = json['id']?.toString();
    driverName = json['driverName'];
    driverInitials = json['driverInitials'];
    rating = (json['rating'] as num?)?.toDouble();
    // الأرقام بتتقري كـ num الأول عشان لو الباك بعت 112.0 بدل 112 الكود ميضربش
    ridesCount = (json['ridesCount'] as num?)?.toInt();
    carModel = json['carModel'];
    carColor = json['carColor'];
    plateNumber = json['plateNumber'];
    pickupPoint = json['pickupPoint'];
    pickupTime = json['pickupTime'];
    timeRange = json['timeRange'];
    dropoffPoint = json['dropoffPoint'];
    days = json['days'] != null ? List<String>.from(json['days']) : null;
    seatsLeft = (json['seatsLeft'] as num?)?.toInt();
    currency = json['currency'];
    yourShare = json['yourShare'] as num?;
    totalTripCost = json['totalTripCost'] as num?;
    participantsCount = (json['participantsCount'] as num?)?.toInt();
    sharedByText = json['sharedByText'];
    costNote = json['costNote'];
  }

  String? id;
  String? driverName;
  String? driverInitials;
  double? rating;
  int? ridesCount;
  String? carModel;
  String? carColor;
  String? plateNumber;
  String? pickupPoint;
  String? pickupTime;
  String? timeRange;
  String? dropoffPoint;
  List<String>? days;
  int? seatsLeft;
  String? currency;
  num? yourShare;
  num? totalTripCost;
  int? participantsCount;
  String? sharedByText;
  String? costNote;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['driverName'] = driverName;
    map['driverInitials'] = driverInitials;
    map['rating'] = rating;
    map['ridesCount'] = ridesCount;
    map['carModel'] = carModel;
    map['carColor'] = carColor;
    map['plateNumber'] = plateNumber;
    map['pickupPoint'] = pickupPoint;
    map['pickupTime'] = pickupTime;
    map['timeRange'] = timeRange;
    map['dropoffPoint'] = dropoffPoint;
    map['days'] = days;
    map['seatsLeft'] = seatsLeft;
    map['currency'] = currency;
    map['yourShare'] = yourShare;
    map['totalTripCost'] = totalTripCost;
    map['participantsCount'] = participantsCount;
    map['sharedByText'] = sharedByText;
    map['costNote'] = costNote;
    return map;
  }
}
