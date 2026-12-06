
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import 'logger_service.dart';
import 'local_file_logger.dart';

class ErrorHandler {

  //===========================================================================
  // Convert Technical Errors Into User-Friendly Messages
  //===========================================================================

  static String getUserMessage(
    dynamic error, {
    String? operation,
  }) {

    if (error is DioException) {

      switch (error.type) {

        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'The request is taking too long. Please try again.';

        case DioExceptionType.connectionError:
          return 'Unable to connect. Please check your internet connection.';

        case DioExceptionType.badResponse:

          final statusCode = error.response?.statusCode;
          final responseData = error.response?.data;

          String? errorCode;

          if (responseData is Map) {

            errorCode = responseData['code']?.toString();

            if (errorCode == null &&
                responseData['error'] is Map) {

              errorCode =
                  responseData['error']['code']?.toString();

            }
          }

          // Backend-specific error codes.

          switch (errorCode) {

            case 'PATIENT_NOT_FOUND':
              return 'No patient found with this ID. Please verify and try again.';

            case 'INVALID_PATIENT_ID':
              return 'Please enter a valid Patient ID.';

            case 'PATIENT_SEARCH_FAILED':
            case 'PRESCRIPTION_RETRIEVAL_FAILED':
              return 'Unable to retrieve patient details. Please try again later.';
          }

          // HTTP status codes.

          switch (statusCode) {

            case 400:
              return 'Invalid information. Please check and try again.';

            case 401:
              return 'Your session has expired. Please log in again.';

            case 403:
              return 'You are not authorised to perform this action.';

            case 404:
              return 'The requested resource could not be found. Please try again.';

            case 409:
              return 'This request conflicts with an existing record.';

            case 429:
              return 'Too many attempts. Please wait and try again.';

            case 500:
            case 502:
            case 503:
            case 504:
              return 'Our server is temporarily unavailable. Please try again later.';

            default:
              return 'We could not complete your request. Please try again.';
          }

        case DioExceptionType.cancel:
          return 'The request was cancelled.';

        case DioExceptionType.badCertificate:
          return 'A secure connection could not be established.';

        case DioExceptionType.unknown:
          return 'Something went wrong. Please try again.';
      }
    }

    return 'Something went wrong. Please try again.';
  }


  //===========================================================================
  // Generic Exception Handler
  //===========================================================================

  static Future<void> handle(
    dynamic error, {
    StackTrace? stack,
    BuildContext? context,
  }) async {

    await LoggerService.error(
      'Handled exception: ${error.runtimeType}',
      error: error,
      stack: stack,
    );

    if (context != null) {

      try {

        final messenger = ScaffoldMessenger.of(context);

        messenger.showSnackBar(
          SnackBar(
            content: Text(
              getUserMessage(error),
            ),
          ),
        );

      } catch (_) {
        // UI notification failure should not mask original error.
      }
    }
  }


  //===========================================================================
  // Retrieve Local Log File
  //===========================================================================

  static Future<String?> getLocalLogPath() async {
    return await LocalFileLogger.getLogPath();
  }

}
