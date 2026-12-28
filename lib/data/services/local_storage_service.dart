import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stateless wrapper around SharedPreferences for JSON persistence.
class LocalStorageService {
  LocalStorageService(this._prefs);

  static const String _activeMatchKey = 'beedo_active_match_v1';
  static const String _lastPlayerNamesKey = 'beedo_last_player_names_v1';
  static const String _lastStartingScoreKey = 'beedo_last_starting_score_v1';
  static const String _isDarkModeKey = 'beedo_is_dark_mode_v1';

  final SharedPreferences _prefs;

  Map<String, dynamic>? readMatchJson() {
    final raw = _prefs.getString(_activeMatchKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeMatchJson(Map<String, dynamic> json) async {
    await _prefs.setString(_activeMatchKey, jsonEncode(json));
  }

  Future<void> clearMatch() async {
    await _prefs.remove(_activeMatchKey);
  }

  List<String> readLastPlayerNames() {
    return _prefs.getStringList(_lastPlayerNamesKey) ?? const [];
  }

  Future<void> writeLastPlayerNames(List<String> names) async {
    await _prefs.setStringList(_lastPlayerNamesKey, names);
  }

  int? readLastStartingScore() {
    return _prefs.getInt(_lastStartingScoreKey);
  }

  Future<void> writeLastStartingScore(int score) async {
    await _prefs.setInt(_lastStartingScoreKey, score);
  }

  bool readIsDarkMode() {
    return _prefs.getBool(_isDarkModeKey) ?? true;
  }

  Future<void> writeIsDarkMode(bool isDarkMode) async {
    await _prefs.setBool(_isDarkModeKey, isDarkMode);
  }
}
