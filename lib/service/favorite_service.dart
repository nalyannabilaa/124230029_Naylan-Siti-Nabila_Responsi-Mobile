import '../model/favorite_model.dart';
import 'package:hive/hive.dart';

class FavoriteService {
  static const String boxName = 'favorites';

  static Future<Box<FavoriteItem>> _getBox() async {
    if (!Hive.isBoxOpen(boxName)) {
      print('⚠️ [FAV_SERVICE] Box not open, opening now...');
      return await Hive.openBox<FavoriteItem>(boxName);
    }
    return Hive.box<FavoriteItem>(boxName);
  }

  static Future<void> addFavorite(FavoriteItem item) async {
    try {
      print('➕ [FAV_SERVICE] Adding favorite: ${item.id}');
      final box = await _getBox();
      await box.put(item.id, item);
      print('✅ [FAV_SERVICE] Favorite added successfully');
    } catch (e) {
      print('❌ [FAV_SERVICE] Error adding favorite: $e');
      rethrow;
    }
  }

  static Future<void> removeFavorite(String id, String type) async {
    try {
      print('➖ [FAV_SERVICE] Removing favorite: $id');
      final box = await _getBox();
      await box.delete(id);
      print('✅ [FAV_SERVICE] Favorite removed successfully');
    } catch (e) {
      print('❌ [FAV_SERVICE] Error removing favorite: $e');
      rethrow;
    }
  }

  static Future<bool> isFavorite(String id, String type) async {
    try {
      final box = await _getBox();
      final result = box.containsKey(id);
      print('🔍 [FAV_SERVICE] isFavorite($id): $result');
      return result;
    } catch (e) {
      print('❌ [FAV_SERVICE] Error checking favorite: $e');
      return false;
    }
  }

  static Future<List<FavoriteItem>> getFavoritesByType(String type) async {
    try {
      final box = await _getBox();
      final result = box.values.where((item) => item.type == type).toList();
      print('📋 [FAV_SERVICE] getFavoritesByType($type): ${result.length} items');
      return result;
    } catch (e) {
      print('❌ [FAV_SERVICE] Error getting favorites by type: $e');
      return [];
    }
  }

  static Future<List<FavoriteItem>> getAllFavorites() async {
    try {
      final box = await _getBox();
      final result = box.values.toList();
      print('📋 [FAV_SERVICE] getAllFavorites: ${result.length} items');
      return result;
    } catch (e) {
      print('❌ [FAV_SERVICE] Error getting all favorites: $e');
      return [];
    }
  }
}