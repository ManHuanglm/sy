/// 主播模型
class AnchorModel {
  final int id;
  final String name;
  final String avatar;
  final int viewers;
  final String category;

  const AnchorModel({
    required this.id,
    required this.name,
    required this.avatar,
    required this.viewers,
    required this.category,
  });

  factory AnchorModel.fromJson(Map<String, dynamic> json) {
    return AnchorModel(
      id: json['id'] as int,
      name: json['name'] as String,
      avatar: json['avatar'] as String? ?? '',
      viewers: json['viewers'] as int? ?? 0,
      category: json['category'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatar': avatar,
        'viewers': viewers,
        'category': category,
      };
}
