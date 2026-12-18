import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Lightweight logger that emits structured logs in debug builds.
abstract final class AppLogger {
  static void debug(String message, {String name = 'RentalMobile'}) {
    if (!kDebugMode) return;
    developer.log(message, name: name, level: 500);
  }

  static void info(String message, {String name = 'RentalMobile'}) {
    if (!kDebugMode) return;
    developer.log(message, name: name, level: 800);
  }

  static void warning(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String name = 'RentalMobile',
  }) {
    if (!kDebugMode) return;
    developer.log(
      message,
      name: name,
      level: 900,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String name = 'RentalMobile',
  }) {
    developer.log(
      message,
      name: name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
