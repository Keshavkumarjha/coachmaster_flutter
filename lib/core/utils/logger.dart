// lib/core/utils/logger.dart
import 'package:flutter/foundation.dart';

class AppLogger {
  static void info(String msg)    => _log('ℹ️', msg);
  static void network(String msg) => _log('🌐', msg);
  static void error(String msg)   => _log('❌', msg);
  static void warning(String msg) => _log('⚠️', msg);
  static void debug(String msg)   => _log('🔍', msg);

  static void _log(String prefix, String msg) {
    if (kDebugMode) debugPrint('$prefix [CoachMaster] $msg');
  }
}
