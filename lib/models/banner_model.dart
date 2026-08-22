/// Banner 模型
class BannerModel {
  final int id;
  final String title;
  final String cover;
  final String link;

  const BannerModel({
    required this.id,
    required this.title,
    required this.cover,
    required this.link,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as int,
      title: json['title'] as String,
      cover: json['cover'] as String? ?? '',
      link: json['link'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'cover': cover,
        'link': link,
      };
}
