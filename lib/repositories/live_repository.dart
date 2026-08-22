import 'package:free_video/core/constants/api_constants.dart';
import 'package:free_video/core/utils/logger_util.dart';
import 'package:free_video/models/anchor_model.dart';
import 'package:free_video/network/dio_client.dart';

/// 直播仓库
class LiveRepository {
  static const bool _useMock = true;
  static const Duration _mockDelay = Duration(milliseconds: 400);

  /// 按分类获取主播列表
  /// [categoryIndex] 0=推荐 1=英雄联盟 2=王者荣耀 3=穿越火线
  Future<List<AnchorModel>> getAnchorList(int categoryIndex) async {
    if (_useMock) return _mockAnchors(categoryIndex);
    final resp = await DioClient.instance.get<List<AnchorModel>>(
      ApiConstants.liveList,
      queryParameters: {'category': categoryIndex},
      fromJsonT: (json) => (json as List)
          .map((e) => AnchorModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    if (!resp.isSuccess) throw Exception(resp.msg);
    return resp.data ?? [];
  }

  Future<List<AnchorModel>> _mockAnchors(int categoryIndex) async {
    await Future.delayed(_mockDelay);
    LoggerUtil.d('mock anchor list category=$categoryIndex');
    return _allMockAnchors.where((a) => a.id ~/ 100 == categoryIndex).toList();
  }

  Future<List<AnchorModel>> searchAnchor(String keyword) async {
    await Future.delayed(_mockDelay);
    final kw = keyword.trim().toLowerCase();
    if (kw.isEmpty) return const [];
    return _allMockAnchors.where((a) {
      return a.name.toLowerCase().contains(kw) || a.category.toLowerCase().contains(kw);
    }).toList();
  }
}

const List<AnchorModel> _allMockAnchors = [
  AnchorModel(id: 1, name: '神枪CL', avatar: '', viewers: 0, category: '逆战丨房间id:5853061'),
  AnchorModel(id: 2, name: '神枪小子丶', avatar: '', viewers: 0, category: '无畏契约丨房间id:5683739'),
  AnchorModel(id: 3, name: '造化神枪', avatar: '', viewers: 0, category: '英雄联盟丨房间id:6945531'),
  AnchorModel(id: 4, name: '带带神枪手', avatar: '', viewers: 0, category: '英雄联盟丨房间id:173591'),
  AnchorModel(id: 5, name: '狙击手神枪', avatar: '', viewers: 0, category: '王者荣耀丨房间id:7855720'),
  AnchorModel(id: 6, name: '战就战彡神枪手', avatar: '', viewers: 0, category: 'DNF手游丨房间id:11790889'),
  AnchorModel(id: 7, name: '川神枪真刚', avatar: '', viewers: 0, category: 'DOTA2丨房间id:7793362'),
  AnchorModel(id: 8, name: '蔚璃-暴躁銛阿姨', avatar: '', viewers: 858, category: '枪神纪丨房间id:21875853'),
  AnchorModel(id: 9, name: '糖兔Two', avatar: '', viewers: 12000, category: '推荐'),
  AnchorModel(id: 10, name: 'MAX-老街', avatar: '', viewers: 8500, category: '推荐'),
  AnchorModel(id: 101, name: '主播A', avatar: '', viewers: 5000, category: '英雄联盟'),
  AnchorModel(id: 102, name: '主播B', avatar: '', viewers: 3200, category: '英雄联盟'),
  AnchorModel(id: 201, name: '主播C', avatar: '', viewers: 1800, category: '王者荣耀'),
  AnchorModel(id: 301, name: '主播D', avatar: '', viewers: 900, category: '穿越火线'),
];
