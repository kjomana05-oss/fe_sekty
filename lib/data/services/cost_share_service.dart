import 'package:fe_sekty/api/model/ride.dart';

/// نتيجة تقسيم تكلفة الرحلة، جاهزة للعرض في الشاشات.
class CostShare {
  final num totalTripCost; // التكلفة الكلية للرحلة
  final int ridersCount; // عدد الركاب (من غير السائق)
  final num yourShare; // نصيب الراكب الواحد
  final String currency;

  const CostShare({
    required this.totalTripCost,
    required this.ridersCount,
    required this.yourShare,
    this.currency = 'EGP',
  });

  /// عدد اللي بيقسموا التكلفة: السائق + الركاب.
  int get participantsCount => ridersCount + 1;

  /// نص زي "Shared by driver + 3 riders".
  String get sharedByText => ridersCount == 1
      ? 'Shared by driver + 1 rider'
      : 'Shared by driver + $ridersCount riders';

  /// مبلغ بالعملة زي "EGP 50" (من غير .0 لو الرقم صحيح).
  String format(num amount) {
    final String value = amount == amount.roundToDouble()
        ? amount.round().toString()
        : amount.toStringAsFixed(2);
    return '$currency $value';
  }
}

/// المكان الوحيد اللي بيحسب نصيب كل راكب. الشاشات بتستخدم [CostShareService.instance]
/// بس، فتغيير طريقة الحساب مش محتاج أي تعديل في الـ UI.
abstract interface class CostShareService {
  // TODO(backend): بدّلوا MockCostShareService بالتنفيذ النهائي (قيم محسوبة من الباك أو الـ AI،
  // زي ride.yourShare و ride.totalTripCost اللي راجعين من الـ API) في السطر ده بس.
  static const CostShareService instance = MockCostShareService();

  /// الحساب من مدخلات أساسية (أي قيمة ممكن تكون null).
  CostShare calculate({
    num? totalTripCost,
    double? distanceKm,
    String? vehicleType,
    int? ridersCount,
    String? currency,
  });

  /// الحساب لرحلة جاية من الـ API.
  CostShare forRide(Ride ride);
}

/// حساب مؤقت بسيط: التكلفة الكلية ÷ (السائق + الركاب).
/// آمن تمامًا: مفيش قسمة على صفر ولا null.
class MockCostShareService implements CostShareService {
  const MockCostShareService();

  // تكلفة تقريبية للكيلومتر لو الرحلة مفيهاش تكلفة كلية (قيمة مؤقتة)
  static const double _mockCostPerKm = 5;

  @override
  CostShare calculate({
    num? totalTripCost,
    double? distanceKm,
    String? vehicleType, // مش مستخدم في الحساب المؤقت؛ متاح للحساب النهائي
    int? ridersCount,
    String? currency,
  }) {
    // التكلفة الكلية: من البيانات، وإلا تقدير من المسافة، وإلا صفر
    num total = 0;
    if (totalTripCost != null && totalTripCost.isFinite && totalTripCost > 0) {
      total = totalTripCost;
    } else if (distanceKm != null && distanceKm.isFinite && distanceKm > 0) {
      total = distanceKm * _mockCostPerKm;
    }

    // راكب واحد على الأقل (المستخدم نفسه)، فالقسمة دايمًا على 2 أو أكتر
    final int riders = (ridersCount == null || ridersCount < 1) ? 1 : ridersCount;
    final int participants = riders + 1; // + السائق لأنه بيدفع نصيب برضه

    // النصيب مقرّب لأقرب جنيه لفوق عشان التكلفة تتغطى
    final num share = total <= 0 ? 0 : (total / participants).ceil();

    return CostShare(
      totalTripCost: total,
      ridersCount: riders,
      yourShare: share,
      currency: (currency == null || currency.isEmpty) ? 'EGP' : currency,
    );
  }

  @override
  CostShare forRide(Ride ride) {
    // participantsCount في الرحلة = السائق + الركاب، فالركاب = العدد - 1
    final int? riders =
    ride.participantsCount == null ? null : ride.participantsCount! - 1;
    return calculate(
      totalTripCost: ride.totalTripCost,
      vehicleType: ride.carModel,
      ridersCount: riders,
      currency: ride.currency,
    );
  }
}
