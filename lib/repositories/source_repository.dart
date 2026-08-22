import 'dart:convert';

import 'package:free_video/core/constants/source_rule_json.dart';
import 'package:free_video/core/utils/logger_util.dart';
import 'package:free_video/models/source_model.dart';

/// 站源规则仓库：获取推荐站源 / 自定义站源 / 解析源
/// _useMock=true：直接解析内置的源.txt JSON（kSourceRuleJson）
class SourceRepository {
  static const bool _useMock = true;
  static const Duration _mockDelay = Duration(milliseconds: 300);

  /// 加载完整的站源规则包（parse + sites）
  Future<SourceRuleBundle> loadBundle() async {
    if (_useMock) return _mockBundle();
    // TODO: 网络/本地存储加载真实 JSON
    throw UnimplementedError('真实站源加载尚未实现');
  }

  /// 获取推荐站源列表（即内置 sites 的前半部分或全部）
  Future<List<SourceSiteModel>> getRecommendedSites() async {
    final bundle = await loadBundle();
    return bundle.sites;
  }

  /// 获取自定义站源列表（当前 mock 为空；真实场景从本地存储读取）
  Future<List<SourceSiteModel>> getCustomSites() async {
    // 真实场景从 SP/DB 读取
    return const [];
  }

  /// 获取解析源列表
  Future<List<ParseSourceModel>> getParseSources() async {
    final bundle = await loadBundle();
    return bundle.parse;
  }

  /// 获取支持搜索的站源列表（searchable=1）
  Future<List<SourceSiteModel>> getSearchableSites() async {
    final sites = await getRecommendedSites();
    return sites.where((s) => s.searchable == 1).toList();
  }

  Future<SourceRuleBundle> _mockBundle() async {
    await Future.delayed(_mockDelay);
    LoggerUtil.d('mock load source bundle');
    try {
      final jsonMap = jsonDecode(kSourceRuleJson) as Map<String, dynamic>;
      return SourceRuleBundle.fromJson(jsonMap);
    } catch (e, s) {
      LoggerUtil.e('解析内置源 JSON 失败', e, s);
      return const SourceRuleBundle(parse: [], sites: []);
    }
  }
}
