import 'package:flutter/material.dart';
import 'package:free_video/pages/history/history_page.dart';
import 'package:free_video/pages/lab/lab_page.dart';
import 'package:free_video/pages/player/player_page.dart';
import 'package:free_video/pages/search/search_page.dart';
import 'package:free_video/pages/setting/setting_page.dart';
import 'package:free_video/pages/source/source_page.dart';
import 'package:free_video/pages/theme/theme_page.dart';
import 'package:free_video/widgets/common/main_scaffold.dart';

/// 路由名称常量统一管理，禁止硬编码字符串路由名（规范第八条）
/// 直播/电视作为底部导航 tab，由 MainScaffold 内部 IndexedStack 管理，不走路由
class AppRoutes {
  static const String home = '/home';
  static const String player = '/player';
  static const String search = '/search';
  static const String setting = '/setting';
  static const String lab = '/lab';
  static const String source = '/source';
  static const String history = '/history';
  static const String theme = '/theme';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const MainScaffold());
      case player:
        return MaterialPageRoute(
          builder: (_) => PlayerPage(args: PlayerPageArgs.fromSettings(settings)),
        );
      case search:
        final args = settings.arguments;
        SearchType type = SearchType.video;
        String? keyword;
        if (args is Map) {
          keyword = args['keyword'] as String?;
          final typeName = args['type'] as String?;
          type = _parseSearchType(typeName);
        } else if (args is String) {
          keyword = args;
        }
        return MaterialPageRoute(
          builder: (_) => SearchPage(
            initialKeyword: keyword,
            initialType: type,
          ),
        );
      case setting:
        return MaterialPageRoute(builder: (_) => const SettingPage());
      case lab:
        return MaterialPageRoute(builder: (_) => const LabPage());
      case source:
        return MaterialPageRoute(builder: (_) => const SourcePage());
      case history:
        return MaterialPageRoute(builder: (_) => const HistoryPage());
      case theme:
        return MaterialPageRoute(builder: (_) => const ThemePage());
      default:
        return MaterialPageRoute(builder: (_) => const MainScaffold());
    }
  }

  static String? _extractSearchKeyword(RouteSettings settings) {
    final args = settings.arguments;
    if (args is Map) {
      return args['keyword'] as String?;
    }
    if (args is String) return args;
    return null;
  }

  static SearchType _parseSearchType(String? name) {
    switch (name) {
      case 'live':
        return SearchType.live;
      case 'tv':
        return SearchType.tv;
      default:
        return SearchType.video;
    }
  }
}
