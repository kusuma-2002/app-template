// Company: AppifyRetail.
// Author: Kusuma
// Version: 1.0
// Date: 2024-11-22

// Description:
// CustomLogger class is used to print the statements in any type.

// Modifications:

// import 'package:logger/logger.dart';

// class CustomLogger {
//   static final _logger = Logger(
//       output: ConsoleOutput(),
//       printer: PrettyPrinter(
//         methodCount: 3,
//         errorMethodCount: 5,
//         colors: true,
//         printEmojis: true,
//       ));

//   static void debug(dynamic message) {
//     _logger.d('\x1B[36m$message\x1B[0m'); // Cyan for debug
//   }

//   static void info(dynamic message) {
//     _logger.i('\x1B[32m$message\x1B[0m'); // Green for info
//   }

//   static void warn(dynamic message) {
//     _logger.w('\x1B[33m$message\x1B[0m'); // Yellow for warning
//   }

//   static void error(dynamic message, [dynamic error, StackTrace? StackTrace]) {
//     _logger.e('\x1B[31m$message\x1B[0m',
//         error: error, stackTrace: StackTrace); // Red for errors
//   }

//   static void verbose(dynamic message) {
//     _logger.v('\x1B[35m$message\x1B[0m'); // magenta for verbose
//   }
// }
import 'package:logger/logger.dart';

class CustomLogPrinter extends LogPrinter {
  static const String _reset = '\x1B[0m';
  static const String _red = '\x1B[31m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';
  static const String _blue = '\x1B[34m';
  static const String _magenta = '\x1B[35m';
  static const String _cyan = '\x1B[36m';

  // Emoji icons for different log levels
  static const String _errorEmoji = '❌ ';
  static const String _warningEmoji = '⚠️ ';
  static const String _infoEmoji = 'ℹ️ ';
  static const String _debugEmoji = '🔍 ';
  static const String _dangerEmoji = '💀 ';

  @override
  List<String> log(LogEvent event) {
    final color = _getColorForLevel(event.level);
    final emoji = _getEmojiForLevel(event.level);
    // final time = DateTime.now().toString().split('.').first;

    return ['$color$emoji ${event.message}$_reset'];
  }

  String _getColorForLevel(Level level) { 
    switch (level) {
      case Level.verbose:
        return _magenta;
      case Level.debug:
        return _blue;
      case Level.info:
        return _green;
      case Level.warning:
        return _yellow;
      case Level.error:
        return _red;
      case Level.wtf:
        return _cyan;
      default:
        return _reset;
    }
  }

  String _getEmojiForLevel(Level level) {
    switch (level) {
      case Level.verbose:
        return '';
      case Level.debug:
        return _debugEmoji;
      case Level.info:
        return _infoEmoji;
      case Level.warning:
        return _warningEmoji;
      case Level.error:
        return _errorEmoji;
      case Level.wtf:
        return _dangerEmoji;
      default:
        return '';
    }
  }
}

class CustomLogger {
  static final Logger _logger = Logger(
      printer: CustomLogPrinter(),
      // level: kDebugMode ? Level.debug : Level.info,
      level: Level.verbose);

  // static void verbose(dynamic message) {
  //   _logger.v(message);
  // }

  static void debug(dynamic message,
      [DateTime? dateTime, dynamic error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, time: dateTime, stackTrace: stackTrace);
  }

  static void info(dynamic message,
      [DateTime? dateTime, dynamic error, StackTrace? stackTrace]) {
    _logger.i(message, time: dateTime, error: error, stackTrace: stackTrace);
  }

  static void warning(dynamic message,
      [DateTime? dateTime, dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, time: dateTime, error: error, stackTrace: stackTrace);
  }

  static void error(dynamic message,
      [DateTime? dateTime, dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, time: dateTime, error: error, stackTrace: stackTrace);
  }

  // static void wtf(String message) {
  //   _logger.wtf(message);
  // }

  static void api(String endpoint, {bool isSuccess = true, String? data}) {
    if (isSuccess) {
      _logger.i(
          '🌐 API Call Success: $endpoint ${data != null ? '| Data: $data' : ''}');
    } else {
      _logger.e(
          '🌐 API Call Failed: $endpoint ${data != null ? '| Error: $data' : ''}');
    }
  }

  static void network(String message, {bool isSuccess = true}) {
    if (isSuccess) {
      _logger.i('🔌 Network: $message');
    } else {
      _logger.e('🔌 Network Error: $message');
    }
  }

  static void navigation(String from, String to) {
    _logger.d('🔄 Navigation: $from → $to');
  }
}
