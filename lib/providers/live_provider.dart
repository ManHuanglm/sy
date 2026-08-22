import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/models/anchor_model.dart';
import 'package:free_video/repositories/live_repository.dart';

final liveRepositoryProvider = Provider<LiveRepository>((ref) {
  return LiveRepository();
});

/// 主播列表（按分类）
final anchorListProvider = FutureProvider.autoDispose
    .family<List<AnchorModel>, int>((ref, categoryIndex) async {
  final repo = ref.watch(liveRepositoryProvider);
  return repo.getAnchorList(categoryIndex);
});
