import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Lightweight developer logging for the local-first MVP.
///
/// Logs are enabled only in debug builds. Keep messages generic: never include
/// medicine names, instructions, profile names, or other health information.
abstract final class AppLogger {
  static const _rootName = 'CareCircle';

  static void debug(String category, String message) {
    if (!kDebugMode) return;
    developer.log(message, name: '$_rootName.$category', level: 500);
  }

  static void error(
    String category,
    String message,
    Object exception,
    StackTrace stackTrace,
  ) {
    if (!kDebugMode) return;
    developer.log(
      message,
      name: '$_rootName.$category',
      level: 1000,
      error: exception,
      stackTrace: stackTrace,
    );
  }
}
