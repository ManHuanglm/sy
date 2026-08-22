import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/models/source_model.dart';
import 'package:free_video/repositories/source_repository.dart';

final sourceRepositoryProvider = Provider<SourceRepository>((ref) {
  return SourceRepository();
});

/// 推荐站源列表（tab 0：推荐）
final recommendedSitesProvider =
    FutureProvider.autoDispose<List<SourceSiteModel>>((ref) async {
  final repo = ref.watch(sourceRepositoryProvider);
  return repo.getRecommendedSites();
});

/// 自定义站源列表（tab 1：自定义）
final customSitesProvider =
    FutureProvider.autoDispose<List<SourceSiteModel>>((ref) async {
  final repo = ref.watch(sourceRepositoryProvider);
  return repo.getCustomSites();
});

/// 解析源列表
final parseSourcesProvider =
    FutureProvider.autoDispose<List<ParseSourceModel>>((ref) async {
  final repo = ref.watch(sourceRepositoryProvider);
  return repo.getParseSources();
});
