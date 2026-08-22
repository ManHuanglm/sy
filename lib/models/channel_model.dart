/// 电视频道模型
class ChannelModel {
  final int id;
  final String name;
  final String logo;
  final String streamUrl;
  final String category;

  const ChannelModel({
    required this.id,
    required this.name,
    required this.logo,
    required this.streamUrl,
    required this.category,
  });

  factory ChannelModel.fromJson(Map<String, dynamic> json) {
    return ChannelModel(
      id: json['id'] as int,
      name: json['name'] as String,
      logo: json['logo'] as String? ?? '',
      streamUrl: json['streamUrl'] as String? ?? '',
      category: json['category'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'logo': logo,
        'streamUrl': streamUrl,
        'category': category,
      };
}
