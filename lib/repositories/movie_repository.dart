import 'package:free_video/core/constants/api_constants.dart';
import 'package:free_video/core/utils/logger_util.dart';
import 'package:free_video/models/banner_model.dart';
import 'package:free_video/models/movie_model.dart';
import 'package:free_video/network/dio_client.dart';

/// 影视仓库：聚合网络/本地缓存数据
/// Widget 不得直接调用 Dio，全部走 Repository（规范第五条）
/// 当前 _useMock=true 返回本地 mock 数据；接入真实接口时设为 false
class MovieRepository {
  static const bool _useMock = true;
  static const Duration _mockDelay = Duration(milliseconds: 400);

  /// 按分类 tab 获取影视列表
  /// [tabIndex] 0=电影 1=电视剧 2=综艺 3=动漫
  Future<List<MovieModel>> getMovieList(int tabIndex) async {
    if (_useMock) return _mockMovies(tabIndex);
    final resp = await DioClient.instance.get<List<MovieModel>>(
      ApiConstants.movieList,
      queryParameters: {'type': tabIndex},
      fromJsonT: (json) => (json as List)
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    if (!resp.isSuccess) throw Exception(resp.msg);
    return resp.data ?? [];
  }

  /// 获取首页 Banner
  Future<List<BannerModel>> getBannerList() async {
    if (_useMock) return _mockBanners();
    final resp = await DioClient.instance.get<List<BannerModel>>(
      ApiConstants.movieList,
      queryParameters: {'banner': 1},
      fromJsonT: (json) => (json as List)
          .map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    if (!resp.isSuccess) throw Exception(resp.msg);
    return resp.data ?? [];
  }

  /// 搜索
  Future<List<MovieModel>> search(String keyword) async {
    if (_useMock) {
      return _allMockMovies.where((m) => m.title.contains(keyword)).toList();
    }
    final resp = await DioClient.instance.get<List<MovieModel>>(
      ApiConstants.movieSearch,
      queryParameters: {'kw': keyword},
      fromJsonT: (json) => (json as List)
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    if (!resp.isSuccess) throw Exception(resp.msg);
    return resp.data ?? [];
  }

  // ===== mock 数据 =====
  Future<List<MovieModel>> _mockMovies(int tabIndex) async {
    await Future.delayed(_mockDelay);
    LoggerUtil.d('mock movie list tab=$tabIndex');
    return _allMockMovies.where((m) => m.source == '$tabIndex').toList();
  }

  Future<List<BannerModel>> _mockBanners() async {
    await Future.delayed(_mockDelay);
    return const [
      BannerModel(id: 1, title: '重温经典 畅玩无限\nNES/FC 模拟器', cover: '', link: ''),
      BannerModel(id: 2, title: '聚合全网影视\n免费追剧不发愁', cover: '', link: ''),
      BannerModel(id: 3, title: '电视直播 随时随地\n央视卫视 一键直达', cover: '', link: ''),
    ];
  }
}

/// 所有 mock 影视数据（source 字段对应 tabIndex）
const List<MovieModel> _allMockMovies = [
  MovieModel(
      id: 1, title: '镖人：风起大漠', cover: '', date: '2026-02-17', source: '0'),
  MovieModel(id: 2, title: '战狼2', cover: '', date: '2017-07-27', source: '0'),
  MovieModel(id: 3, title: '四渡赤水', cover: '', date: '1983-01-01', source: '0'),
  MovieModel(
      id: 4, title: '火遮眼（普通话）', cover: '', date: '2026-06-11', source: '0'),
  MovieModel(id: 5, title: '猎枭风暴', cover: '', date: '2026-02-04', source: '0'),
  MovieModel(id: 6, title: '八仙', cover: '', date: '2026-01-01', source: '0'),
  MovieModel(id: 7, title: '剧名示例1', cover: '', date: '2026-01-01', source: '1'),
  MovieModel(id: 8, title: '剧名示例2', cover: '', date: '2026-02-02', source: '1'),
  MovieModel(id: 9, title: '综艺示例1', cover: '', date: '2026-01-01', source: '2'),
  MovieModel(
      id: 10, title: '动漫示例1', cover: '', date: '2026-01-01', source: '3'),
];
