import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/models/anchor_model.dart';
import 'package:free_video/models/channel_model.dart';
import 'package:free_video/providers/live_provider.dart';
import 'package:free_video/providers/tv_provider.dart';
import 'package:free_video/providers/vod_cms_provider.dart';
import 'package:free_video/repositories/vod_cms_repository.dart';

final searchProvider =
    FutureProvider.autoDispose.family<List<SearchSiteResult>, (String, int)>(
  (ref, params) async {
    final repo = ref.watch(vodCmsRepositoryProvider);
    final (keyword, page) = params;
    return repo.searchVod(keyword, page: page);
  },
);

final liveSearchProvider =
    FutureProvider.autoDispose.family<List<AnchorModel>, String>(
  (ref, keyword) {
    final repo = ref.watch(liveRepositoryProvider);
    return repo.searchAnchor(keyword);
  },
);

final tvSearchProvider =
    FutureProvider.autoDispose.family<List<ChannelModel>, String>(
  (ref, keyword) {
    final repo = ref.watch(tvRepositoryProvider);
    return repo.searchChannel(keyword);
  },
);

const List<String> kHotSearchWords = [
  '大江大河之岁月如歌',
  '繁花',
  '长风渡',
  '与凤行',
  '城中之城',
  '狂飙',
  '三体',
  '流浪地球',
  '满江红',
  '消失的她',
];

const List<String> kHotLiveWords = [
  '神枪小子',
  'zkl',
  '798',
  'dank1ng',
  '黑神话钟馗实机演示公布',
  '山猫直播间被弹幕说脸红',
  '炉石传说',
  '1995',
  'EDG官宣Stew加入',
  '90798',
];

const List<String> kHotTvWords = [
  'CCTV-1',
  '湖南卫视',
  '浙江卫视',
  '东方卫视',
  'CCTV-5',
  'CCTV-6',
  '江苏卫视',
  '北京卫视',
  '安徽卫视',
  '翡翠台',
];
