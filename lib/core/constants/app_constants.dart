/// 应用全局常量（字符串、key、版本、正则等）
class AppConstants {
  static const String appName = '闪映';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  /// SharedPreferences Key 统一管理，禁止硬编码
  static const String keyTheme = 'app_theme';
  static const String keyPlayerType = 'player_type';
  static const String keyDebugMode = 'debug_mode';
  static const String keyHistory = 'play_history';
  static const String keySources = 'video_sources';
  static const String keyHomeListCache = 'cache_home_list';
}

/// 资源路径常量，禁止代码里硬写 'assets/xxx.png'（规范第九条）
class AppAssets {
  static const String imageHome = 'assets/images/home.png';
  static const String imageLive = 'assets/images/live.png';
  static const String imageTv = 'assets/images/tv.png';
}
