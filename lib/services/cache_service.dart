import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static const String _moodsKey = 'cached_moods';
  static const String _notesKey = 'cached_notes';

  static Future<void> cacheMoods(List<dynamic> moods) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_moodsKey, jsonEncode(moods));
  }

  static Future<List<dynamic>> getCachedMoods() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_moodsKey);
    if (data == null) return [];
    return jsonDecode(data) as List<dynamic>;
  }

  static Future<void> cacheNotes(List<dynamic> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesKey, jsonEncode(notes));
  }

  static Future<List<dynamic>> getCachedNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_notesKey);
    if (data == null) return [];
    return jsonDecode(data) as List<dynamic>;
  }
}
