import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:free_video/core/constants/app_constants.dart';
import 'package:free_video/core/utils/logger_util.dart';
import 'package:free_video/models/source_model.dart';
import 'package:free_video/models/vod_detail_model.dart';
import 'package:free_video/providers/source_provider.dart';
import 'package:free_video/repositories/source_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 单个解析源最大并发数（防止一次性打满所有源被封）
const int _maxConcurrentParses = 5;

class VodCmsRepository {
  final SourceRepository _sourceRepo;
  final Dio _dio;

  /// 单个解析源超时
  static const Duration _perParseTimeout = Duration(seconds: 5);

  /// CMS 搜索接口超时
  static const Duration _searchTimeout = Duration(seconds: 15);

  VodCmsRepository({
    required SourceRepository sourceRepo,
    Dio? dio,
  })  : _sourceRepo = sourceRepo,
        _dio = dio ?? Dio(BaseOptions(connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 15))) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (opt, h) {
        opt.headers['User-Agent'] =
            'Mozilla/5.0 (Linux; Android 11; TVBoxOS) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36';
        return h.next(opt);
      },
      onError: (e, h) {
        LoggerUtil.e('VodCms DioError ${e.requestOptions.uri}', e.error, e.stackTrace);
        return h.next(e);
      },
    ));
  }

  Future<CmsVodDetail> getVodDetail(String sourceKey, String vodId) async {
    final site = await _findSiteByKey(sourceKey);
    if (site == null) throw Exception('未找到站源 $sourceKey');
    final apiBase = _normalizeApi(site.api);
    final uri = _appendQuery(apiBase, {'ac': 'detail', 'ids': vodId});
    LoggerUtil.d('CMS detail: $uri');
    final response = await _dio.getUri(Uri.parse(uri));
    final Map<String, dynamic> json = _ensureJsonMap(response.data);
    final parsed = CmsVodDetailResponse.fromJson(json);
    if (!parsed.success) throw Exception(parsed.msg.isEmpty ? 'CMS 返回失败' : parsed.msg);
    final detail = parsed.firstOrNull;
    if (detail == null) throw Exception('CMS 返回空内容');
    return detail;
  }

  /// 从指定站源拉取首页列表数据（ac=detail 含播放线路）
  /// 支持按 t=分类ID 筛选，pg=分页
  /// 先读本地缓存（仅 pg=1 且无分类筛选时持久化，避免缓存污染），
  /// 拉取失败时回退缓存（仅 pg=1 情况）
  Future<HomeListResponse> getHomeList({
    int page = 1,
    String sourceKey = 'hongniu',
    String? typeId,
  }) async {
    final cacheKey = '${AppConstants.keyHomeListCache}_$sourceKey';
    final sp = await SharedPreferences.getInstance();
    final isFirstPageAll = page == 1 && (typeId == null || typeId.isEmpty);

    try {
      final site = await _findSiteByKey(sourceKey);
      if (site == null) throw Exception('未找到站源 $sourceKey');
      final apiBase = _normalizeApi(site.api);
      final query = <String, String>{'ac': 'detail', 'pg': page.toString()};
      if (typeId != null && typeId.isNotEmpty) {
        query['t'] = typeId;
      }
      final uri = _appendQuery(apiBase, query);
      LoggerUtil.d('CMS home list: $uri');
      final response = await _dio.getUri(Uri.parse(uri)).timeout(_searchTimeout);
      final Map<String, dynamic> json = _ensureJsonMap(response.data);
      final parsed = CmsVodDetailResponse.fromJson(json);

      // 首页（pg=1 全部分类）持久化缓存
      if (isFirstPageAll && parsed.list.isNotEmpty) {
        final jsonStr = jsonEncode({
          'list': parsed.list.map((d) => d.toJson()).toList(),
          'class': parsed.classList.map((c) => c.toJson()).toList(),
          'page': parsed.page,
          'pagecount': parsed.pagecount,
          'total': parsed.total,
        });
        await sp.setString(cacheKey, jsonStr);
        LoggerUtil.d(
            'Home list cached: ${parsed.list.length} items / ${parsed.classList.length} categories from $sourceKey');
      }

      return HomeListResponse(
        categories: parsed.classList,
        list: parsed.list,
        page: parsed.page,
        pagecount: parsed.pagecount,
        total: parsed.total,
      );
    } catch (e) {
      LoggerUtil.e('getHomeList network error', e, null);
    }

    // 回退缓存（仅 pg=1 无分类筛选情况提供缓存数据）
    if (isFirstPageAll) {
      final cached = sp.getString(cacheKey);
      if (cached != null && cached.isNotEmpty) {
        final map = jsonDecode(cached) as Map<String, dynamic>;
        final list = (map['list'] as List?) ?? [];
        final classes = (map['class'] as List?) ?? [];
        LoggerUtil.d('Home list loaded from cache: ${list.length} items / ${classes.length} cats');
        return HomeListResponse(
          categories: classes
              .map((e) => CmsCategory.fromJson(e))
              .where((c) => c.typeName.isNotEmpty)
              .toList(),
          list: list
              .map((e) => CmsVodDetail.fromJson(e as Map<String, dynamic>))
              .toList(),
          page: (map['page'] as int?) ?? 1,
          pagecount: (map['pagecount'] as int?) ?? 1,
          total: (map['total'] as int?) ?? 0,
        );
      }
    }

    return HomeListResponse(
      categories: const [],
      list: const [],
      page: page,
      pagecount: 1,
      total: 0,
    );
  }

  /// 并发搜索：对支持搜索的站源并发发起搜索请求
  /// 返回按站源分组的结果列表
  Future<List<SearchSiteResult>> searchVod(String keyword, {int page = 1}) async {
    final sites = await _sourceRepo.getSearchableSites();
    if (sites.isEmpty) return [];

    final results = <SearchSiteResult>[];
    final futures = <Future<SearchSiteResult?>>[];
    final successCount = <String>[];
    final failCount = <String>[];

    for (final site in sites) {
      futures.add(_searchFromSite(site, keyword, page).then((result) {
        if (result != null && result.vods.isNotEmpty) {
          successCount.add(site.key);
          return result;
        } else {
          failCount.add('${site.key}(empty)');
          return null;
        }
      }).catchError((e) {
        LoggerUtil.d('Search failed at ${site.key}: $e');
        failCount.add('${site.key}(err)');
        return null;
      }));
    }

    final list = await Future.wait(futures);
    for (final item in list) {
      if (item != null && item.vods.isNotEmpty) results.add(item);
    }

    LoggerUtil.d('Search summary: ${results.length}/${sites.length} sources returned results. '
        'Success: ${successCount.join(', ')}. Failed/Empty: ${failCount.length} sources');

    return results;
  }

  Future<SearchSiteResult?> _searchFromSite(
      SourceSiteModel site, String keyword, int page) async {
    final apiBase = _normalizeApi(site.api);

    // Strategy 1: Try with ac=list (standard CMS search)
    final result1 = await _trySearchRequest(apiBase, site, keyword, page, useAcList: true);
    if (result1 != null && result1.vods.isNotEmpty) return result1;

    // Strategy 2: Try without ac parameter (some CMS use default list action)
    final result2 = await _trySearchRequest(apiBase, site, keyword, page, useAcList: false);
    if (result2 != null && result2.vods.isNotEmpty) return result2;

    return null;
  }

  Future<SearchSiteResult?> _trySearchRequest(
    String apiBase,
    SourceSiteModel site,
    String keyword,
    int page, {
    required bool useAcList,
  }) async {
    final queryParams = <String, String>{
      'wd': keyword,
      'pg': page.toString(),
    };
    if (useAcList) {
      queryParams['ac'] = 'list';
      queryParams['t'] = '';
    }

    final uri = _appendQuery(apiBase, queryParams);
    LoggerUtil.d('CMS search ${site.key}${useAcList ? "(ac=list)" : "(no ac)"}: $uri');

    try {
      final response = await _dio
          .getUri(Uri.parse(uri))
          .timeout(_searchTimeout);

      if (response.statusCode != 200) {
        LoggerUtil.d('CMS search ${site.key} status=${response.statusCode}');
        return null;
      }

      final data = response.data;
      if (data == null) return null;

      final Map<String, dynamic> json = _ensureJsonMap(data);

      // Try standard CMS format first
      final parsed = CmsVodDetailResponse.fromJson(json);
      if (parsed.list.isNotEmpty) {
        final vods = parsed.list.map((d) {
          return SearchVodItem(
            vodId: d.vodId,
            vodName: d.vodName,
            vodPic: d.vodPic,
            typeName: d.typeName,
            vodRemarks: d.vodRemarks,
            sourceKey: site.key,
            sourceName: site.name,
          );
        }).toList();
        return SearchSiteResult(
          sourceKey: site.key,
          sourceName: site.name,
          total: parsed.total,
          vods: vods,
        );
      }

      // Fallback: try to extract list from alternative formats
      final altList = _extractAlternativeList(json);
      if (altList != null && altList.isNotEmpty) {
        final vods = altList.map((d) {
          return SearchVodItem(
            vodId: d['vod_id']?.toString() ?? '',
            vodName: d['vod_name']?.toString() ?? '',
            vodPic: d['vod_pic']?.toString() ?? '',
            typeName: d['type_name']?.toString() ?? '',
            vodRemarks: d['vod_remarks']?.toString() ?? '',
            sourceKey: site.key,
            sourceName: site.name,
          );
        }).where((v) => v.vodName.isNotEmpty).toList();
        if (vods.isNotEmpty) {
          return SearchSiteResult(
            sourceKey: site.key,
            sourceName: site.name,
            total: vods.length,
            vods: vods,
          );
        }
      }

      return null;
    } catch (e) {
      LoggerUtil.d('CMS search ${site.key} error: $e');
      return null;
    }
  }

  List<Map<String, dynamic>>? _extractAlternativeList(Map<String, dynamic> json) {
    // Some CMS use 'data' -> 'list' format
    final data = json['data'];
    if (data is Map<String, dynamic>) {
      final innerList = data['list'];
      if (innerList is List) {
        return innerList.whereType<Map<String, dynamic>>().toList();
      }
      // Some use 'data' as direct list
      if (data.containsKey('vod_id') || data.containsKey('vod_name')) {
        return [data];
      }
    }
    // Some return list directly at root
    final rootList = json['list'];
    if (rootList is List && rootList.isNotEmpty) {
      return rootList.whereType<Map<String, dynamic>>().toList();
    }
    return null;
  }

  /// P3 增强：并发解析 — 同时发出所有 parse 请求，第一个成功即返回
  ///
  /// 为防止一次性请求太多被封，限制同时并发数为 [_maxConcurrentParses]
  Future<ParseUrlResult> resolvePlayUrl(String episodeUrl) async {
    final raw = await _sourceRepo.getParseSources();
    final parseList = <ParseSourceModel>[];
    for (final e in raw) {
      final fixed = _normalizeApi(e.url);
      if (fixed.startsWith('http://') || fixed.startsWith('https://')) {
        parseList.add(e.url == fixed ? e : ParseSourceModel(name: e.name, url: fixed));
      }
    }
    if (parseList.isEmpty) {
      return ParseUrlResult(
        playableUrl: episodeUrl,
        message: '无可用解析源，使用原始地址',
        resolved: false,
      );
    }

    // P3: 分批发起并发请求，每批最多 _maxConcurrentParses 个
    String lastErr = '';
    for (var batchStart = 0;
        batchStart < parseList.length;
        batchStart += _maxConcurrentParses) {
      final batchEnd = (batchStart + _maxConcurrentParses < parseList.length)
          ? batchStart + _maxConcurrentParses
          : parseList.length;
      final batch = parseList.sublist(batchStart, batchEnd);

      final completer = Completer<ParseUrlResult>();
      final running = <Future<ParseUrlResult>>[];

      for (final p in batch) {
        final f = _resolveOneParse(p.url, episodeUrl)
            .timeout(_perParseTimeout, onTimeout: () {
          throw TimeoutException('parse timeout ${p.url}');
        }).catchError((e) {
          lastErr = e.toString();
          return const ParseUrlResult(playableUrl: '', resolved: false);
        });
        running.add(f);
        f.then((result) {
          if (result.resolved && !completer.isCompleted) {
            completer.complete(result);
          }
        });
      }

      final allDone = Future.wait(running);
      // 谁先完成：成功结果 or 全部失败
      await Future.any([completer.future, allDone]);

      if (completer.isCompleted) {
        // 取消剩余未完成的请求（通过 ignore 避免 unhandled error）
        for (final f in running) {
          f.ignore();
        }
        return completer.future;
      }
    }

    return ParseUrlResult(
      playableUrl: episodeUrl,
      message: '所有解析源失败：$lastErr，回退原始 URL',
      resolved: false,
    );
  }

  /// P2 增强：注入 Referer 头（从 episodeUrl 提取源站域名）
  Future<ParseUrlResult> _resolveOneParse(String parseUrl, String episodeUrl) async {
    final separator = parseUrl.contains('?') ? '&' : '?';
    final target = '$parseUrl${separator}url=${Uri.encodeComponent(episodeUrl)}';
    LoggerUtil.d('Parse: $target');

    // P2: 注入 Referer，解决部分解析源因防盗链返回 403
    final referer = _extractReferer(episodeUrl);
    final options = Options(headers: {
      if (referer != null) 'Referer': referer,
      if (referer != null) 'Origin': _extractOrigin(referer) ?? '',
    });

    final response = await _dio.get(target, options: options);
    final text = response.data?.toString() ?? '';

    // 1) JSON {code,data:{url}} 或 {url}
    try {
      if (text.trim().startsWith('{')) {
        final j = jsonDecode(text) as Map<String, dynamic>;
        final data = j['data'];
        String? url;
        if (data is Map) {
          url = (data as Map<String, dynamic>)['url'] as String?;
        }
        url ??= j['url'] as String?;
        if (url != null && url.isNotEmpty) {
          return ParseUrlResult(playableUrl: url, message: parseUrl, resolved: true);
        }
      }
    } catch (_) {}

    // 2) 正则嗅探直链
    const pattern =
        '(https?:[^\\s"\u0027<>]+\\.(?:m3u8|mp4|flv|webm)[^\\s"\u0027<>]*)';
    final m = RegExp(pattern).firstMatch(text);
    if (m != null) {
      return ParseUrlResult(playableUrl: m.group(1)!, message: 'sniff $parseUrl', resolved: true);
    }
    return const ParseUrlResult(playableUrl: '', resolved: false);
  }

  /// 从播放页 URL 提取 Referer 域名
  static String? _extractReferer(String url) {
    final u = Uri.tryParse(url);
    if (u == null || !u.hasAuthority) return null;
    return '${u.scheme}://${u.host}${u.hasPort ? ':${u.port}' : ''}/';
  }

  static String? _extractOrigin(String referer) {
    final u = Uri.tryParse(referer);
    if (u == null) return null;
    return '${u.scheme}://${u.host}${u.hasPort ? ':${u.port}' : ''}';
  }

  Future<SourceSiteModel?> _findSiteByKey(String key) async {
    final list = await _sourceRepo.getRecommendedSites();
    for (final s in list) {
      if (s.key == key) return s;
    }
    return list.isEmpty ? null : list.first;
  }

  static String _normalizeApi(String api) {
    String s = api.trim();
    if (s.isEmpty) return s;
    if (s.startsWith('http://') || s.startsWith('https://')) return s;
    if (s.contains('/') || s.contains(':')) return 'https://$s';
    if (RegExp(r'^[a-zA-Z0-9.\-]+$').hasMatch(s)) return 'https://$s';
    return s;
  }

  static String _appendQuery(String baseUrl, Map<String, String> q) {
    final sep = baseUrl.contains('?') ? '&' : '?';
    final qs = q.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
    return '$baseUrl$sep$qs';
  }

  static Map<String, dynamic> _ensureJsonMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String) return jsonDecode(data) as Map<String, dynamic>;
    if (data is Map) return Map<String, dynamic>.from(data);
    return const {};
  }
}

/// 单站源搜索结果
class SearchSiteResult {
  final String sourceKey;
  final String sourceName;
  final int total;
  final List<SearchVodItem> vods;
  const SearchSiteResult({
    required this.sourceKey,
    required this.sourceName,
    required this.total,
    required this.vods,
  });
}

/// 搜索结果中的单个影片
class SearchVodItem {
  final String vodId;
  final String vodName;
  final String vodPic;
  final String typeName;
  final String vodRemarks;
  final String sourceKey;
  final String sourceName;
  const SearchVodItem({
    required this.vodId,
    required this.vodName,
    required this.vodPic,
    required this.typeName,
    required this.vodRemarks,
    required this.sourceKey,
    required this.sourceName,
  });
}
