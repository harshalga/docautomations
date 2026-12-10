
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import 'log_storage.dart';

class LoggerService {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 3,
      errorMethodCount: 5,
      lineLength: 80,
    ),
  );

  //-------------------------------------------------------------------------
  // Initialization
  //-------------------------------------------------------------------------

  static Future<void> init() async {
    await LogStorage.init();

    await info(
      'Prescriptor application logger initialized.',
    );
  }

  //-------------------------------------------------------------------------
  // Information
  //-------------------------------------------------------------------------

  static Future<void> info(String message) async {
    _logger.i(message);
    await LogStorage.write('INFO: $message');
  }

  //-------------------------------------------------------------------------
  // Debug
  //-------------------------------------------------------------------------

  static Future<void> debug(String message) async {
    _logger.d(message);
    await LogStorage.write('DEBUG: $message');
  }

  //-------------------------------------------------------------------------
  // Warning
  //-------------------------------------------------------------------------

  static Future<void> warn(String message) async {
    _logger.w(message);
    await LogStorage.write('WARN: $message');
  }

  //-------------------------------------------------------------------------
  // Error
  //-------------------------------------------------------------------------

  // static Future<void> error(
  //   String message, {
  //   dynamic error,
  //   StackTrace? stack,
  // }) async {
  //   _logger.e(message);

  //   // Store only the controlled message.
  //   // Do not persist raw exceptions or stack traces.
  //   await LogStorage.write(
  //     'ERROR: $message',
  //   );

  //   // Retain detailed diagnostics in the local debug console.
  //   if (kDebugMode) {
  //     developer.log(
  //       message,
  //       name: 'app.logger',
  //       error: error,
  //       stackTrace: stack,
  //     );
  //   }
  // }


static Future<void> error(
  String message, {
  dynamic error,
  StackTrace? stack,
  String? details,
}) async {
  _logger.e(
    message,
     error,
     stack,
  );

  final logMessage = details == null || details.trim().isEmpty
      ? 'ERROR: $message'
      : 'ERROR: $message\nDETAILS: $details';

  await LogStorage.write(logMessage);

  // Retain the full exception and stack trace only
  // in the local debug console.
  if (kDebugMode) {
    developer.log(
      message,
      name: 'app.logger',
      error: error,
      stackTrace: stack,
    );
  }
}


  //-------------------------------------------------------------------------
  // Flutter Errors
  //-------------------------------------------------------------------------

  static Future<void> logFlutterError(
    FlutterErrorDetails details,
  ) async {
    const message = 'Flutter framework error occurred.';

    _logger.e(message);

    await LogStorage.write(
      'FLUTTER_ERROR: $message',
    );

    if (kDebugMode) {
      developer.log(
        message,
        name: 'app.logger',
        error: details.exception,
        stackTrace: details.stack,
      );
    }
  }

  //-------------------------------------------------------------------------
  // Uncaught Zoned Errors
  //-------------------------------------------------------------------------

  static Future<void> logZonedError(
    dynamic error,
    StackTrace stack,
  ) async {
    const message = 'Uncaught asynchronous error occurred.';

    _logger.e(message);

    await LogStorage.write(
      'ZONED_ERROR: $message',
    );

    if (kDebugMode) {
      developer.log(
        message,
        name: 'app.logger',
        error: error,
        stackTrace: stack,
      );
    }
  }

  //-------------------------------------------------------------------------
  // Retrieve Logs
  //-------------------------------------------------------------------------

  static Future<String?> getLogContent() async {
    final content = await LogStorage.read();

    if (content.trim().isEmpty) {
      return null;
    }

    return content;
  }
}
