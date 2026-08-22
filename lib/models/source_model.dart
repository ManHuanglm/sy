/// 站源类型标签
class SourceType {
  static const String free = 'free';
  static const String cms = 'CMS';
  static const String live = '直播';
  static const String custom = '自定义';
}

/// 单个站源（影视站点）模型
class SourceSiteModel {
  final String key;
  final String name;

  /// 站源类型：1=CMS 点播采集
  final int type;

  /// 采集 API 地址
  final String api;

  /// 是否支持搜索：1 支持 / 0 不支持
  final int searchable;

  /// 是否支持筛选：1 支持 / 0 不支持
  final int filterable;

  /// 版本号（从 api 域名推断或 mock，源.txt 无此字段）
  final String version;

  /// 是否已添加到本地
  final bool added;

  const SourceSiteModel({
    required this.key,
    required this.name,
    required this.type,
    required this.api,
    required this.searchable,
    required this.filterable,
    this.version = '',
    this.added = true,
  });

  /// 展示用的类型标签
  String get typeLabel {
    // 简单根据名称关键词映射，源.txt 默认都是 CMS 采集
    if (name.toLowerCase().contains('free')) return SourceType.free;
    if (name.contains('电视') || name.contains('直播')) return SourceType.live;
    return SourceType.cms;
  }

  /// 标签颜色
  int get typeLabelColor {
    switch (typeLabel) {
      case SourceType.free:
        return 0xFFE64962;
      case SourceType.live:
        return 0xFF1677FF;
      case SourceType.custom:
        return 0xFFFAAD14;
      default:
        return 0xFFE64962; // CMS 用红色
    }
  }

  factory SourceSiteModel.fromJson(Map<String, dynamic> json) {
    return SourceSiteModel(
      key: json['key'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: (json['type'] as num?)?.toInt() ?? 1,
      api: json['api'] as String? ?? '',
      searchable: (json['searchable'] as num?)?.toInt() ?? 1,
      filterable: (json['filterable'] as num?)?.toInt() ?? 1,
      version: json['version'] as String? ?? _extractVersion(json['api']),
      added: (json['added'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'name': name,
        'type': type,
        'api': api,
        'searchable': searchable,
        'filterable': filterable,
        'version': version,
        'added': added,
      };

  /// 从 api URL 中简单推断版本号（源.txt 没提供 version 字段）
  static String _extractVersion(dynamic api) {
    final url = (api ?? '').toString();
    // 对已知的源匹配预设版本号
    const versions = <String, String>{
      'hongniuzy2': '2020123',
      '1ziapi': '20260105',
      'kuapi': '20260105',
      'hw8.live': '20250121',
      '360zy.com': '20240618',
      'free': '20250928',
      'tiankongapi': '20240301',
      'NfQd1SD': '20240819',
      '49zyw': '20240819',
      'ffzyapi': '20230901',
      '1ziapi.com': '20230901',
      'zuidazy': '20231101',
      'jszyapi': '20260116',
    };
    for (final k in versions.keys) {
      if (url.contains(k)) return versions[k]!;
    }
    // 默认用一个假版本
    return '2024${url.length.toString().padLeft(4, '0').substring(0, 4)}';
  }
}

/// 解析源模型（parse 列表，用于视频解析链接）
///
/// 解析源名可为空；TVBox 的 parse 数组既可能是字符串数组，也可能是对象数组
/// 这里统一保留 name+url 两个字段，fromJson 兼容两种形态。
class ParseSourceModel {
  final String name;
  final String url;
  const ParseSourceModel({this.name = '', required this.url});

  factory ParseSourceModel.fromJson(dynamic json) {
    if (json is String) return ParseSourceModel(url: json);
    if (json is Map) {
      final m = Map<String, dynamic>.from(json);
      return ParseSourceModel(
        name: (m['name'] as String?) ?? '',
        url: (m['url'] as String?) ?? (m as dynamic)?.toString() ?? '',
      );
    }
    return ParseSourceModel(url: json?.toString() ?? '');
  }

  dynamic toJson() => name.isEmpty ? url : {'name': name, 'url': url};
}

/// 站源规则整体结构（对应源.txt）
class SourceRuleBundle {
  final List<ParseSourceModel> parse;
  final List<SourceSiteModel> sites;

  const SourceRuleBundle({
    required this.parse,
    required this.sites,
  });

  factory SourceRuleBundle.fromJson(Map<String, dynamic> json) {
    final parseRaw = (json['parse'] as List?) ?? [];
    final sitesRaw = (json['sites'] as List?) ?? [];
    return SourceRuleBundle(
      parse: parseRaw
          .map((e) => ParseSourceModel.fromJson(e.toString()))
          .toList(),
      sites: sitesRaw
          .map((e) => SourceSiteModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'parse': parse.map((e) => e.toJson()).toList(),
        'sites': sites.map((e) => e.toJson()).toList(),
      };
}
