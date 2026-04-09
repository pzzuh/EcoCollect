import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PrefsStore {
  const PrefsStore();

  static const _settingsKey = 'ecocollect.settings';
  static const _rewardsKey = 'ecocollect.rewards';
  static const _reportQueueKey = 'ecocollect.reportQueue';
  static const _segDownloadedKey = 'ecocollect.segregation.downloaded';

  Future<Map<String, dynamic>?> readJson(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    return null;
  }

  Future<List<dynamic>?> readJsonList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is List) return decoded;
    return null;
  }

  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(value));
  }

  Future<void> writeJsonList(String key, List<dynamic> value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(value));
  }

  Future<Map<String, dynamic>?> readSettings() => readJson(_settingsKey);
  Future<void> writeSettings(Map<String, dynamic> v) => writeJson(_settingsKey, v);

  Future<Map<String, dynamic>?> readRewards() => readJson(_rewardsKey);
  Future<void> writeRewards(Map<String, dynamic> v) => writeJson(_rewardsKey, v);

  Future<List<dynamic>?> readReportQueue() => readJsonList(_reportQueueKey);
  Future<void> writeReportQueue(List<dynamic> v) => writeJsonList(_reportQueueKey, v);

  Future<List<dynamic>?> readSegDownloaded() => readJsonList(_segDownloadedKey);
  Future<void> writeSegDownloaded(List<dynamic> v) => writeJsonList(_segDownloadedKey, v);
}

