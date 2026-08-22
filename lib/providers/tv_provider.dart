import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/models/channel_model.dart';
import 'package:free_video/repositories/tv_repository.dart';

final tvRepositoryProvider = Provider<TvRepository>((ref) {
  return TvRepository();
});

/// 电视频道列表（按分类）
final channelListProvider = FutureProvider.autoDispose
    .family<List<ChannelModel>, int>((ref, categoryIndex) async {
  final repo = ref.watch(tvRepositoryProvider);
  return repo.getChannelList(categoryIndex);
});
