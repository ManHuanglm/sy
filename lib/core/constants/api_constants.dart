/// API 地址统一管理，禁止硬编码字符串（规范第六条）
class ApiConstants {
  static const String baseUrl = 'https://api.example.com';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  // 影视
  static const String movieList = '/movie/list';
  static const String movieDetail = '/movie/detail';
  static const String movieSearch = '/movie/search';

  // 直播
  static const String liveList = '/live/list';
  static const String liveDetail = '/live/detail';

  // 电视 IPTV
  static const String tvChannels = '/tv/channels';

  // 站源
  static const String sourceList = '/source/list';
  static const String sourceSubscribe = '/source/subscribe';

  // 用户
  static const String userInfo = '/user/info';
  static const String playHistory = '/user/history';
}
