import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:docautomations/network/dio_client.dart';

class SupportApiService {
    final Dio _dio;

    SupportApiService({
        Dio? dio,
    }) : _dio = dio ?? DioClient.instance;

    static const String _publicEndpoint =
        '/api/support/logs/public';

    static const String _authenticatedEndpoint =
        '/api/support/logs';

    Future<Map<String, dynamic>> sendPreLoginLogs({
        required String logContent,
    }) async {
        return _sendLogs(
            endpoint: _publicEndpoint,
            logContent: logContent,
            skipAuth: true,
        );
    }

    Future<Map<String, dynamic>> sendAuthenticatedLogs({
        required String logContent,
    }) async {
        return _sendLogs(
            endpoint: _authenticatedEndpoint,
            logContent: logContent,
            skipAuth: false,
        );
    }

    Future<Map<String, dynamic>> _sendLogs({
        required String endpoint,
        required String logContent,
        required bool skipAuth,
    }) async {
        if (logContent.trim().isEmpty) {
            throw Exception(
                'No application logs are available.',
            );
        }

        final bytes = utf8.encode(logContent);

        final formData = FormData.fromMap({
            'logs': MultipartFile.fromBytes(
                bytes,
                filename: 'prescriptor_app_logs.txt',
                contentType: DioMediaType.parse('text/plain'),
            ),
        });

        final response = await _dio.post(
            endpoint,
            data: formData,
            options: Options(
                contentType: Headers.multipartFormDataContentType,
                extra: {
                    'skipAuth': skipAuth,
                },
            ),
        );

        final responseData =
            Map<String, dynamic>.from(response.data);

        if (responseData['success'] != true) {
            throw Exception(
                responseData['message'] ??
                    'Unable to submit diagnostic logs.',
            );
        }

        return responseData;
    }
}