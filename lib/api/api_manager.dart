import 'package:fe_sekty/api/api_client.dart';
import 'package:fe_sekty/api/model/api_constants.dart';
import 'package:fe_sekty/api/model/api_end_points.dart';
import 'package:fe_sekty/api/model/ride.dart';
import 'package:fe_sekty/api/model/university.dart';
import 'package:fe_sekty/api/model/university_response.dart';

import 'model/ride_response.dart';

class ApiManager {

/*
-  https://YOUR_MOCK_BASE_URL/universities
*
- authority => server,s name
- */
  static Future<UniversityResponse> getUniversities() async {

// عملت try , catch عشان لو في خطا في توصيل النت مثلا الكود ميضربش مني
    try {

      if (ApiConstants.useMockData) {
        // داتا مؤقتة للجامعات لحد ما الباك يخلص شغل
        await Future.delayed(const Duration(milliseconds: 500));

        return UniversityResponse(
          status: 'ok',
          universities: [
            University(id: '1', name: 'Cairo University', code: 'CU'),
            University(id: '2', name: 'Ain Shams University', code: 'ASU'),
            University(id: '3', name: 'Al-Azhar University', code: 'AZU'),
            University(id: '4', name: 'Helwan University', code: 'HU'),
            University(id: '5', name: 'American University in Cairo', code: 'AUC'),
            University(id: '6', name: 'German University in Cairo', code: 'GUC'),
            University(id: '7', name: 'British University in Egypt', code: 'BUE'),
          ],
        );
      }

      // الـ API الحقيقي (لما ApiConstants.useMockData = false): GET {baseUrl}/universities
      // ApiClient بيبني الـ URL، يحط التوكن، ويحوّل الـ json، ويرمي ApiException برسالة الباك لو فشل.
      var json = await ApiClient.get(ApiEndPoints.universitiesApi);
      return UniversityResponse.fromJson(json);


    } catch (e) {
      rethrow;
    }
  }

/*
-  https://YOUR_MOCK_BASE_URL/rides?origin=Nasr City&destination=Cairo University
*
- authority => server,s name
- */
  // destination = اسم جامعة المستخدم (الرحلات بتتفلتر عليها)، و origin اختياري
  // TODO(backend): فلترة الرحلات على جامعة المستخدم تتم في السيرفر (بالـ destination
  // أو من حساب المستخدم عن طريق التوكن). الداتا المؤقتة تحت مش بتفلتر.
  static Future<RidesResponse> getRides({
    String? origin,
    String? destination,
  }) async {

// عملت try , catch عشان لو في خطا في توصيل النت مثلا الكود ميضربش مني
    try {

      if (ApiConstants.useMockData) {
        // داتا مؤقتة للرحلات لحد ما الباك يخلص شغل
        await Future.delayed(const Duration(milliseconds: 500));

        return RidesResponse(
          status: 'ok',
          originArea: origin ?? 'Nasr City',
          destinationUniversity: destination ?? 'Cairo University',
          rides: [
            Ride(
              id: 'ride_101',
              driverName: 'Karim S.',
              driverInitials: 'KS',
              rating: 4.8,
              ridesCount: 112,
              carModel: 'Hyundai Elantra',
              carColor: 'White',
              plateNumber: 'ABC 1234',
              pickupPoint: 'Makram Ebeid',
              pickupTime: '7:45 AM',
              timeRange: '7:45 – 8:30 AM',
              dropoffPoint: 'Cairo University, Main Gate',
              days: ['Sun', 'Tue', 'Thu'],
              seatsLeft: 2,
              currency: 'EGP',
              yourShare: 50,
              totalTripCost: 200,
              participantsCount: 4,
              sharedByText: 'Shared by driver + 3 riders',
              costNote:
              'Not a taxi fare. The driver pays a share too, so more riders means a lower share for everyone.',
            ),
            Ride(
              id: 'ride_102',
              driverName: 'Hana M.',
              driverInitials: 'HM',
              rating: 4.8,
              ridesCount: 84,
              carModel: 'Kia Cerato',
              carColor: 'Grey',
              plateNumber: 'DEF 5678',
              pickupPoint: 'Abbas El Akkad',
              pickupTime: '8:30 AM',
              timeRange: '8:30 – 9:15 AM',
              dropoffPoint: 'Cairo University, Main Gate',
              days: ['Sun', 'Tue', 'Thu'],
              seatsLeft: 3,
              currency: 'EGP',
              yourShare: 50,
              totalTripCost: 200,
              participantsCount: 4,
              sharedByText: 'Shared by driver + 3 riders',
              costNote:
              'Not a taxi fare. The driver pays a share too, so more riders means a lower share for everyone.',
            ),
            Ride(
              id: 'ride_103',
              driverName: 'Omar Z.',
              driverInitials: 'OZ',
              rating: 4.8,
              ridesCount: 65,
              carModel: 'Nissan Sunny',
              carColor: 'Black',
              plateNumber: 'GHI 9012',
              pickupPoint: 'Mostafa El Nahas',
              pickupTime: '9:00 AM',
              timeRange: '9:00 – 9:45 AM',
              dropoffPoint: 'Cairo University, Main Gate',
              days: ['Sun', 'Tue', 'Thu'],
              seatsLeft: 1,
              currency: 'EGP',
              yourShare: 65,
              totalTripCost: 260,
              participantsCount: 4,
              sharedByText: 'Shared by driver + 3 riders',
              costNote:
              'Not a taxi fare. The driver pays a share too, so more riders means a lower share for everyone.',
            ),
          ],
        );
      }

      // الـ API الحقيقي: GET {baseUrl}/rides?origin=...&destination=...
      // الباك بيرجّع رحلات جامعة المستخدم اللي فيها مقاعد فاضية في يوم جاي (مع التوكن).
      // الـ parameter بيتبعت بس لو مش null
      var json = await ApiClient.get(
        ApiEndPoints.ridesApi,
        query: {'origin': origin, 'destination': destination},
      );
      return RidesResponse.fromJson(json);


    } catch (e) {
      rethrow;
    }
  }

/*
-  POST https://YOUR_MOCK_BASE_URL/rides/{rideId}/join
- */
  // طلب الانضمام لرحلة (زر "Join this ride" في شاشة Trip details)
  // TODO(backend): الطلب محتاج توكن المستخدم في الـ headers لما الـ auth يجهز.
  static Future<void> requestToJoinRide({required String rideId}) async {
    if (ApiConstants.useMockData) {
      // رد مؤقت لحد ما الباك يخلص شغل
      await Future.delayed(const Duration(milliseconds: 700));
      return;
    }

    // POST {baseUrl}/rides/{rideId}/join مع توكن المستخدم؛ أي رد غير 2xx بيرمي ApiException برسالة الباك
    await ApiClient.post(ApiEndPoints.joinRideApi(rideId));
  }

}
