import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/models/banner_model.dart';
import 'package:free_video/models/movie_model.dart';
import 'package:free_video/repositories/movie_repository.dart';

/// Repository 实例 provider
final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  return MovieRepository();
});

/// 影视列表（按分类 tab）
final movieListProvider = FutureProvider.autoDispose
    .family<List<MovieModel>, int>((ref, tabIndex) async {
  final repo = ref.watch(movieRepositoryProvider);
  return repo.getMovieList(tabIndex);
});

/// 首页 Banner 列表
final bannerListProvider =
    FutureProvider.autoDispose<List<BannerModel>>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  return repo.getBannerList();
});

/// 搜索结果
final movieSearchProvider = FutureProvider.autoDispose
    .family<List<MovieModel>, String>((ref, keyword) async {
  if (keyword.isEmpty) return [];
  final repo = ref.watch(movieRepositoryProvider);
  return repo.search(keyword);
});
