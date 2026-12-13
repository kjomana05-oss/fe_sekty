import 'dart:convert';

import 'package:fe_sekty/api/model/api_constants.dart';
import 'package:fe_sekty/api/model/api_end_points.dart';
import 'package:fe_sekty/api/model/ride.dart';
import 'package:fe_sekty/api/model/university.dart';
import 'package:fe_sekty/api/model/university_response.dart';
import 'package:http/http.dart' as http;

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

      // كود الـ API الحقيقي (فعّليه لما الباك يخلص وشيلي الداتا المؤقتة اللي فوق)
      // بيشتغل تلقائيًا لما ApiConstants.useMockData = false
      // https ده نوع ال protocol
      Uri url = Uri.https(
        ApiConstants.baseUrl,
        ApiEndPoints.universitiesApi,
      );
//كده انا عملت ال request

      //دي ال Type بتاع ال API (get)
      // TODO(backend): إضافة headers: {'Authorization': 'Bearer <token>'} لما الـ auth يجهز.
      var response = await http.get(url).timeout(ApiConstants.requestTimeout);
      // و هو هيرد عليا ب feature response عشان كده عملت ال function دي await

      // ال Response جاي في ال body
      var responseBody = response.body; //ال body من نوع string
      // ال body عندي string و هو من نوع json ف هحول من string ل json
      //string ==> json
      var json = jsonDecode(responseBody);

      // و انا مش بشتغل ب json بشتغل ب object ف هحول من json ل object
      //json ==> object
      return UniversityResponse.fromJson(json);

      // اختصار لل 3 سطور اللي فوق
      // UniversityResponse.fromJson(jsonDecode(response.body));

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

      // كود الـ API الحقيقي (فعّليه لما الباك يخلص وشيلي الداتا المؤقتة اللي فوق)
      // بيشتغل تلقائيًا لما ApiConstants.useMockData = false
      // https ده نوع ال protocol
      Uri url = Uri.https(
        ApiConstants.baseUrl,
        ApiEndPoints.ridesApi,
        {
          // الـ ? معناها: الـ parameter بيتبعت بس لو مش null
          'origin': ?origin,
          'destination': ?destination,
        },
      );
//كده انا عملت ال request

      //دي ال Type بتاع ال API (get)
      // TODO(backend): إضافة headers: {'Authorization': 'Bearer <token>'} لما الـ auth يجهز.
      var response = await http.get(url).timeout(ApiConstants.requestTimeout);
      // و هو هيرد عليا ب feature response عشان كده عملت ال function دي await

      // ال Response جاي في ال body
      var responseBody = response.body; //ال body من نوع string
      // ال body عندي string و هو من نوع json ف هحول من string ل json
      //string ==> json
      var json = jsonDecode(responseBody);

      // و انا مش بشتغل ب json بشتغل ب object ف هحول من json ل object
      //json ==> object
      return RidesResponse.fromJson(json);

      // اختصار لل 3 سطور اللي فوق
      // RidesResponse.fromJson(jsonDecode(response.body));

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

    Uri url = Uri.https(
      ApiConstants.baseUrl,
      ApiEndPoints.joinRideApi(rideId),
    );
    var response = await http.post(url).timeout(ApiConstants.requestTimeout);

    // أي رد غير 2xx نعتبره فشل ونرجّع رسالة الباك لو موجودة
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = 'Could not send your request. Please try again.';
      try {
        message = jsonDecode(response.body)['message'] ?? message;
      } catch (_) {
        // الـ body مش json: نسيب الرسالة الافتراضية
      }
      throw Exception(message);
    }
  }

}
