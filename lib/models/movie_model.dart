/// 影视模型
/// 注：暂手写 fromJson/toJson 保证项目可独立编译；
/// 接入真实接口后建议迁移至 json_serializable 自动生成（规范第七条）
class MovieModel {
  final int id;
  final String title;
  final String cover;
  final String date;
  final String source;

  /// CMS 采集字段：vodId 用于跳转播放详情
  final String vodId;

  /// CMS 采集字段：站源 key（如 hongniu）
  final String sourceKey;

  /// CMS 采集字段：更新状态（如"更新至第10集"）
  final String vodRemarks;

  /// CMS 采集字段：分类名称（如"电影"、"电视剧"）
  final String typeName;

  const MovieModel({
    required this.id,
    required this.title,
    required this.cover,
    required this.date,
    required this.source,
    this.vodId = '',
    this.sourceKey = '',
    this.vodRemarks = '',
    this.typeName = '',
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] as int,
      title: json['title'] as String,
      cover: json['cover'] as String? ?? '',
      date: json['date'] as String? ?? '',
      source: json['source'] as String? ?? '',
      vodId: json['vodId'] as String? ?? '',
      sourceKey: json['sourceKey'] as String? ?? '',
      vodRemarks: json['vodRemarks'] as String? ?? '',
      typeName: json['typeName'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'cover': cover,
        'date': date,
        'source': source,
        'vodId': vodId,
        'sourceKey': sourceKey,
        'vodRemarks': vodRemarks,
        'typeName': typeName,
      };
}
