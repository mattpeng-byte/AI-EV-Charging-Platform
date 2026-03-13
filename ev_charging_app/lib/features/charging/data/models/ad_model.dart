class AdModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String actionUrl;
  final DateTime expiresAt;

  const AdModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.actionUrl,
    required this.expiresAt,
  });

  factory AdModel.fromJson(Map<String, dynamic> json) => AdModel(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        imageUrl: json['image_url'] ?? '',
        actionUrl: json['action_url'] ?? '',
        expiresAt: DateTime.parse(json['expires_at']),
      );
}
