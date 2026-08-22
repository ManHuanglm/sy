import 'package:free_video/core/constants/api_constants.dart';
import 'package:free_video/core/utils/logger_util.dart';
import 'package:free_video/models/channel_model.dart';
import 'package:free_video/network/dio_client.dart';

/// 电视 IPTV 仓库
class TvRepository {
  static const bool _useMock = true;
  static const Duration _mockDelay = Duration(milliseconds: 400);

  /// 按分类获取频道列表
  /// [categoryIndex] 0=央视 1=卫视 2=港澳台 3=影视体育
  Future<List<ChannelModel>> getChannelList(int categoryIndex) async {
    if (_useMock) return _mockChannels(categoryIndex);
    final resp = await DioClient.instance.get<List<ChannelModel>>(
      ApiConstants.tvChannels,
      queryParameters: {'category': categoryIndex},
      fromJsonT: (json) => (json as List)
          .map((e) => ChannelModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    if (!resp.isSuccess) throw Exception(resp.msg);
    return resp.data ?? [];
  }

  Future<List<ChannelModel>> _mockChannels(int categoryIndex) async {
    await Future.delayed(_mockDelay);
    LoggerUtil.d('mock channel list category=$categoryIndex');
    return _allMockChannels.where((c) => c.id ~/ 100 == categoryIndex).toList();
  }

  Future<List<ChannelModel>> searchChannel(String keyword) async {
    await Future.delayed(_mockDelay);
    final kw = keyword.trim().toLowerCase();
    if (kw.isEmpty) return const [];
    return _allMockChannels.where((c) {
      return c.name.toLowerCase().contains(kw) || c.category.toLowerCase().contains(kw);
    }).toList();
  }
}

const List<ChannelModel> _allMockChannels = [
  ChannelModel(id: 1, name: 'CCTV1', logo: '', streamUrl: '', category: '央视'),
  ChannelModel(id: 2, name: 'CCTV2', logo: '', streamUrl: '', category: '央视'),
  ChannelModel(id: 3, name: 'CCTV3', logo: '', streamUrl: '', category: '央视'),
  ChannelModel(id: 4, name: 'CCTV4', logo: '', streamUrl: '', category: '央视'),
  ChannelModel(id: 5, name: 'CCTV5', logo: '', streamUrl: '', category: '央视'),
  ChannelModel(id: 101, name: '湖南卫视', logo: '', streamUrl: '', category: '卫视'),
  ChannelModel(id: 102, name: '浙江卫视', logo: '', streamUrl: '', category: '卫视'),
  ChannelModel(id: 201, name: '翡翠台', logo: '', streamUrl: '', category: '港澳台'),
  ChannelModel(id: 202, name: '凤凰卫视', logo: '', streamUrl: '', category: '港澳台'),
  ChannelModel(
      id: 301, name: 'CCTV6 电影', logo: '', streamUrl: '', category: '影视体育'),
  ChannelModel(
      id: 302, name: 'CCTV5 体育', logo: '', streamUrl: '', category: '影视体育'),
];
