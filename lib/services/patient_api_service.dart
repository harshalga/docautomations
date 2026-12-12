
import 'package:dio/dio.dart';

import 'package:docautomations/network/dio_client.dart';


class PatientApiService {

  //===========================================================================
  // Constructor
  //===========================================================================

  PatientApiService({
    Dio? dio,
  }) : _dio =
          dio ?? DioClient.instance;


  //===========================================================================
  // Dependencies
  //===========================================================================

  final Dio _dio;


  //===========================================================================
  // Endpoints
  //===========================================================================

  static const String _baseEndpoint =
      "/api/patients";





  //===========================================================================
  // Find Patient By PPID
  //===========================================================================
  //
  // GET /api/patients/ppid/:ppid
  //
  // The backend uses the authenticated doctor ID from JWT.
  //
  // Returns:
  //
  // {
  //   patient,
  //   patientDoctor,
  //   prescription
  // }
  //
  // prescription may be null when the patient has never been
  // prescribed by this doctor.
  //
  //===========================================================================

  Future<Map<String, dynamic>> findPatientByPpid(
    String ppid,
  ) async {

    final response =
        await _dio.get(
      "$_baseEndpoint/ppid/${Uri.encodeComponent(ppid.trim())}",
    );

    return Map<String, dynamic>.from(
      response.data,
    );
  }


//-------------------------------------------------------------------------
// DEMOGRAPHIC PATIENT SEARCH
//-------------------------------------------------------------------------

Future<Map<String, dynamic>> searchPatientsByDemographics({
  String? mobile,
  String? firstName,
  String? middleName,
  String? lastName,
  String? dob,
}) async {
  final requestData = <String, dynamic>{};

  if (mobile != null && mobile.trim().isNotEmpty) {
    requestData['mobile'] = mobile.trim();
  } else {
    if (firstName == null || firstName.trim().isEmpty) {
      throw ArgumentError('First name is required.');
    }

    if (lastName == null || lastName.trim().isEmpty) {
      throw ArgumentError('Last name is required.');
    }

    if (dob == null || dob.trim().isEmpty) {
      throw ArgumentError('Date of birth is required.');
    }

    requestData['firstName'] = firstName.trim();
    requestData['lastName'] = lastName.trim();
    requestData['dob'] = dob.trim();

    if (middleName != null && middleName.trim().isNotEmpty) {
      requestData['middleName'] = middleName.trim();
    }
  }

  final response = await _dio.post(
    '$_baseEndpoint/demographic-search',
    data: requestData,
  );

  return Map<String, dynamic>.from(response.data);
}

// Future<Map<String, dynamic>> searchPatientsByDemographics({
//   String? mobile,
//   String? firstName,
//   String? middleName,
//   String? lastName,
//   String? dob,
// }) async {
//   final requestData = <String, dynamic>{};

//   if (mobile != null && mobile.trim().isNotEmpty) {
//     requestData['mobile'] = mobile.trim();
//   } else {
//     requestData['firstName'] = firstName?.trim();
//     requestData['lastName'] = lastName?.trim();
//     requestData['dob'] = dob;

//     if (middleName != null && middleName.trim().isNotEmpty) {
//       requestData['middleName'] = middleName.trim();
//     }

//     requestData.removeWhere(
//       (key, value) => value == null || value.toString().isEmpty,
//     );
//   }

//   final response = await _dio.post(
//     '$_baseEndpoint/demographic-search',
//     data: requestData,
//   );

//   return Map<String, dynamic>.from(response.data);
// }

  //===========================================================================
  // Add ABHA ID To Existing Patient
  //===========================================================================
  //
  // PUT /api/patients/:patientId/abha
  //
  // Updates only the ABHA ID.
  // Existing PPID and MongoDB _id remain unchanged.
  //
  //===========================================================================

  Future<Map<String, dynamic>> addPatientAbhaId({
    required String patientId,
    required String abhaId,
  }) async {

    final response = await _dio.put(

      "$_baseEndpoint/$patientId/abha",

      data: {
        "abhaId": abhaId.trim(),
      },

    );

    return Map<String, dynamic>.from(
      response.data,
    );

  }



  //===========================================================================
  // Search Patients
  //===========================================================================
  //
  // GET /api/patients/search?searchText=...
  //
  //===========================================================================

  Future<Map<String, dynamic>> searchPatients({
    required String searchText,
  }) async {

    final response =
        await _dio.get(

      "$_baseEndpoint/search",

      queryParameters: {

        "searchText":
            searchText,

      },

    );

    return Map<String, dynamic>.from(
      response.data,
    );

  }


  //===========================================================================
  // Find Or Create Patient
  //===========================================================================
  //
  // POST /api/patients/
  //
  // Doctor ID is NOT sent from Flutter.
  // The backend obtains it from the authenticated JWT.
  //
  //===========================================================================

  Future<Map<String, dynamic>> findOrCreatePatient(
    Map<String, dynamic> patient,
  ) async {

    final response =
        await _dio.post(

      _baseEndpoint,

      data:
          patient,

    );

    return Map<String, dynamic>.from(
      response.data,
    );

  }


  //===========================================================================
  // Get Patient
  //===========================================================================
  //
  // GET /api/patients/:patientId
  //
  //===========================================================================

  Future<Map<String, dynamic>> getPatient(
    String patientId,
  ) async {

    final response =
        await _dio.get(

      "$_baseEndpoint/$patientId",

    );

    return Map<String, dynamic>.from(
      response.data,
    );

  }


  //===========================================================================
  // Update Patient
  //===========================================================================
  //
  // PUT /api/patients/:patientId
  //
  //===========================================================================

  Future<Map<String, dynamic>> updatePatient(

    String patientId,

    Map<String, dynamic> patient,

  ) async {

    final response =
        await _dio.put(

      "$_baseEndpoint/$patientId",

      data:
          patient,

    );

    return Map<String, dynamic>.from(
      response.data,
    );

  }


  //===========================================================================
  // Delete Patient
  //===========================================================================
  //
  // DELETE /api/patients/:patientId
  //
  //===========================================================================

  Future<Map<String, dynamic>> deletePatient(
    String patientId,
  ) async {

    final response =
        await _dio.delete(

      "$_baseEndpoint/$patientId",

    );

    return Map<String, dynamic>.from(
      response.data,
    );

  }

}

