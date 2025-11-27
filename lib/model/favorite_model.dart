import 'package:hive/hive.dart';
part 'favorite_model.g.dart';

@HiveType(typeId: 1)
class FavoriteItem extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String city;

  @HiveField(3)
  late String pictureId;

  @HiveField(4)
  late double rating;

  @HiveField(5)
  late DateTime savedAt;

  @HiveField(6)
  late String type; // Keep for consistency, always 'articles' for restaurants

  FavoriteItem({
    required this.id,
    required this.name,
    required this.city,
    required this.pictureId,
    required this.rating,
    required this.savedAt,
    required this.type,
  });

  // Simplified fromJson for restaurant data only
  factory FavoriteItem.fromJson(Map<String, dynamic> json, String type) {
    return FavoriteItem(
      id: json['id'].toString(),
      name: json['name'] ?? 'No Name',
      city: json['city'] ?? 'Unknown City',
      pictureId: json['pictureId'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      savedAt: DateTime.now(),
      type: type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'pictureId': pictureId,
      'rating': rating,
      'type': type,
    };
  }

  // Helper to get full image URL
  String get imageUrl => 'https://restaurant-api.dicoding.dev/images/medium/$pictureId';
}