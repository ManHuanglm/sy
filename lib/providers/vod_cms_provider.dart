import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/models/movie_model.dart';
import 'package:free_video/models/vod_detail_model.dart';
import 'package:free_video/providers/source_provider.dart';
import 'package:free_video/repositories/vod_cms_repository.dart';

/// 单例 CMS 仓库
final vodCmsRepositoryProvider = Provider<VodCmsRepository>((ref) {
  return VodCmsRepository(
    sourceRepo: ref.watch(sourceRepositoryProvider),
  );
});

/// 根据站源 key + vodId 获取影片详情
/// family 参数：(sourceKey, vodId)
final vodDetailProvider = FutureProvider.autoDispose
    .family<CmsVodDetail, (String, String)>((ref, args) async {
  final repo = ref.watch(vodCmsRepositoryProvider);
  return repo.getVodDetail(args.$1, args.$2);
});

/// 解析播放页 URL 为直链
final resolvePlayUrlProvider = FutureProvider.autoDispose
    .family<ParseUrlResult, String>((ref, episodeUrl) async {
  final repo = ref.watch(vodCmsRepositoryProvider);
  return repo.resolvePlayUrl(episodeUrl);
});

// ==================== 首页分类 & 分页列表 ====================

const String _kSourceKey = 'hongniu';

/// 首页分类 Tab 参数对象（public，跨 Widget/Provider 使用）
class HomeTabArg {
  final String typeId;
  final String typeName;
  const HomeTabArg(this.typeId, this.typeName);

  @override
  bool operator ==(Object other) =>
      other is HomeTabArg &&
      other.typeId == typeId &&
      other.typeName == typeName;

  @override
  int get hashCode => Object.hash(typeId, typeName);
}

/// 首页分类（Tab）
/// 从 pg=1 全量数据的 CMS 返回值中提取 class 字段
final homeCategoriesProvider =
    FutureProvider.autoDispose<List<CmsCategory>>((ref) async {
  final repo = ref.watch(vodCmsRepositoryProvider);
  final resp = await repo.getHomeList(page: 1, sourceKey: _kSourceKey);
  if (resp.categories.isNotEmpty) return resp.categories;
  // 兜底 tab：解析返回列表中的分类关键词去重
  final types = <String>{};
  for (final d in resp.list) {
    final tn = d.typeName.trim();
    if (tn.isNotEmpty) types.add(tn);
  }
  if (types.isEmpty) {
    return const [
      CmsCategory(typeId: '', typeName: '电影'),
      CmsCategory(typeId: '', typeName: '电视剧'),
      CmsCategory(typeId: '', typeName: '综艺'),
      CmsCategory(typeId: '', typeName: '动漫'),
    ];
  }
  // 只取前 8 个避免过多 tab
  return types.take(8).map((t) => CmsCategory(typeId: '', typeName: t)).toList();
});

/// 按类型（分类ID 或 分类名称关键词）分页加载的影片列表
/// family arg: HomeTabArg(typeId, typeName)
class HomeMoviesNotifier
    extends AutoDisposeFamilyAsyncNotifier<List<MovieModel>, HomeTabArg> {
  int _page = 1;
  int _pagecount = 1;
  bool _hasMore = true;

  @override
  Future<List<MovieModel>> build(HomeTabArg arg) async {
    _page = 1;
    _pagecount = 1;
    _hasMore = true;
    return await _loadNextPage(append: false, arg: arg);
  }

  /// 加载下一页，返回 true 表示成功追加
  Future<bool> loadMore() async {
    if (!_hasMore) return false;
    if (state.isLoading || state.isRefreshing || state.isReloading) return false;
    final nextPage = _page + 1;
    if (_pagecount > 0 && nextPage > _pagecount) {
      _hasMore = false;
      return false;
    }
    _page = nextPage;
    try {
      await _loadNextPage(append: true, arg: arg);
      return true;
    } catch (_) {
      _page = _page - 1;
      return false;
    }
  }

  bool get hasMore => _hasMore;

  Future<List<MovieModel>> _loadNextPage({
    required bool append,
    required HomeTabArg arg,
  }) async {
    final repo = ref.read(vodCmsRepositoryProvider);
    final resp = await repo.getHomeList(
      page: _page,
      sourceKey: _kSourceKey,
      typeId: arg.typeId.isNotEmpty ? arg.typeId : null,
    );
    _page = resp.page;
    _pagecount = resp.pagecount;
    _hasMore = resp.pagecount > resp.page;

    final filtered = _filterByTypeName(resp.list, arg.typeName);
    final movies = _toModels(filtered);

    if (append) {
      final existing = state.valueOrNull ?? <MovieModel>[];
      final updated = [...existing, ...movies];
      state = AsyncData(updated);
      return updated;
    }
    state = AsyncData(movies);
    return movies;
  }

  /// 当 typeId 为空时，按 typeName 关键词列表软匹配
  List<CmsVodDetail> _filterByTypeName(
      List<CmsVodDetail> list, String typeName) {
    if (typeName.isEmpty) return list;
    // 精确匹配优先
    final exact = list.where((d) => d.typeName == typeName).toList();
    if (exact.isNotEmpty) return exact;
    // 前缀/包含匹配
    final soft = list
        .where((d) =>
            d.typeName.contains(typeName) ||
            typeName.contains(d.typeName.replaceAll('片', '')))
        .toList();
    if (soft.isNotEmpty) return soft;
    // 否则返回全部兜底
    return list;
  }

  List<MovieModel> _toModels(List<CmsVodDetail> list) {
    return list.map((d) {
      return MovieModel(
        id: int.tryParse(d.vodId) ?? 0,
        title: d.vodName,
        cover: d.vodPic,
        date: d.vodYear,
        source: '',
        vodId: d.vodId,
        sourceKey: _kSourceKey,
        vodRemarks: d.vodRemarks,
        typeName: d.typeName,
      );
    }).toList();
  }
}

/// 首页按 tab 类型分页加载影片列表
final homeMoviesProvider = AsyncNotifierProvider.autoDispose
    .family<HomeMoviesNotifier, List<MovieModel>, HomeTabArg>(
  HomeMoviesNotifier.new,
);
