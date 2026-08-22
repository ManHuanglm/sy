import 'package:logger/logger.dart';

/// 日志工具类，禁止直接 print（规范第四条第三点）
/// Release 环境自动关闭输出
class LoggerUtil {
  LoggerUtil._();

  static final Logger _logger = Logger(
    level: Level.debug,
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 8,
      colors: true,
      printEmojis: false,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static bool _enableLog = true;

  /// 仅在 Debug 模式开启（Release 自动关闭）
  static void setEnable(bool enable) {
    _enableLog = enable;
  }

  static void d(dynamic msg) {
    if (!_enableLog) return;
    _logger.d(msg);
  }

  static void i(dynamic msg) {
    if (!_enableLog) return;
    _logger.i(msg);
  }

  static void w(dynamic msg, [dynamic error]) {
    if (!_enableLog) return;
    _logger.w(msg, error: error);
  }

  static void e(dynamic msg, [dynamic error, StackTrace? stack]) {
    if (!_enableLog) return;
    _logger.e(msg, error: error, stackTrace: stack);
  }
}
