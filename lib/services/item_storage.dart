
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/item.dart';

class ItemStorage {
  static const String _storageKey = 'findback_items';

  // Save all items to local storage
  static Future<void> saveItems(List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();

    final jsonString = jsonEncode(
      items.map((item) => item.toJson()).toList(),
    );

    final success = await prefs.setString(_storageKey, jsonString);

    if (!success) {
      throw StateError('Failed to save items');
    }
  }

  // Load saved items from local storage
  static Future<List<Item>?> loadItems() async {
    final prefs = await SharedPreferences.getInstance();

    final jsonString = prefs.getString(_storageKey);

    if (jsonString == null) {
      return null;
    }

    final List<dynamic> jsonList = jsonDecode(jsonString);

    return jsonList
        .map((json) => Item.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
