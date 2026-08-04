import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/feedmodel.dart';
import '../model/shortmodel.dart';
import '../utils/constant.dart';

/// Lightweight persistent cache for the first page of high-traffic content.
///
/// SharedPreferences is intentionally used because the project already depends
/// on it and the cached payload is bounded to a small number of items.
class OfflineContentCache {
  OfflineContentCache._();

  static const Duration feedMaxAge = Duration(hours: 12);
  static const Duration reelsMaxAge = Duration(hours: 8);
  static const int maxFeedItems = 20;
  static const int maxReelItems = 20;

  static String get _userScope {
    final value = (Constant.userID ?? 'guest').trim();
    return value.isEmpty ? 'guest' : value;
  }

  static String _key(String type, [String variant = 'default']) =>
      'syf_offline_${type}_${_userScope}_$variant';

  static Future<void> saveFeed(FeedModel model) async {
    final result = model.result ?? const [];
    if (model.status != 200 || result.isEmpty) return;

    final bounded = FeedModel(
      status: model.status,
      message: model.message,
      result: result.take(maxFeedItems).toList(),
      totalRows: model.totalRows,
      totalPage: model.totalPage,
      currentPage: 1,
      morePage: model.morePage,
    );
    await _write(_key('feed'), bounded.toJson());
  }

  static Future<FeedModel?> loadFeed({bool allowExpired = true}) async {
    final payload = await _read(
      _key('feed'),
      maxAge: feedMaxAge,
      allowExpired: allowExpired,
    );
    if (payload == null) return null;
    try {
      return FeedModel.fromJson(payload);
    } catch (_) {
      await removeFeed();
      return null;
    }
  }

  static Future<void> removeFeed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key('feed'));
  }

  static Future<void> saveReels(
    ShortModel model, {
    required String type,
  }) async {
    final result = model.result ?? const [];
    if (model.status != 200 || result.isEmpty) return;

    final bounded = ShortModel(
      status: model.status,
      message: model.message,
      result: result.take(maxReelItems).toList(),
      totalRows: model.totalRows,
      totalPage: model.totalPage,
      currentPage: 1,
      morePage: model.morePage,
    );
    await _write(_key('reels', type), bounded.toJson());
  }

  static Future<ShortModel?> loadReels({
    required String type,
    bool allowExpired = true,
  }) async {
    final payload = await _read(
      _key('reels', type),
      maxAge: reelsMaxAge,
      allowExpired: allowExpired,
    );
    if (payload == null) return null;
    try {
      return ShortModel.fromJson(payload);
    } catch (_) {
      await removeReels(type: type);
      return null;
    }
  }

  static Future<void> removeReels({required String type}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key('reels', type));
  }

  static Future<void> _write(
    String key,
    Map<String, dynamic> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final envelope = jsonEncode(<String, dynamic>{
      'saved_at': DateTime.now().millisecondsSinceEpoch,
      'data': data,
    });
    await prefs.setString(key, envelope);
  }

  static Future<Map<String, dynamic>?> _read(
    String key, {
    required Duration maxAge,
    required bool allowExpired,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;

    try {
      final envelope = jsonDecode(raw);
      if (envelope is! Map) return null;
      final savedAt = int.tryParse(envelope['saved_at']?.toString() ?? '');
      final data = envelope['data'];
      if (savedAt == null || data is! Map) return null;

      final age = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(savedAt),
      );
      if (!allowExpired && age > maxAge) return null;

      return Map<String, dynamic>.from(data);
    } catch (_) {
      await prefs.remove(key);
      return null;
    }
  }
}
