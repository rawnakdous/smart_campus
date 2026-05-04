import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  SettingsService(this._prefs);

  final SharedPreferences _prefs;

  bool get biometricsEnabled => _prefs.getBool(_Keys.biometricsEnabled) ?? false;
  bool get notificationsEnabled =>
      _prefs.getBool(_Keys.notificationsEnabled) ?? true;
  bool get offlineMode => _prefs.getBool(_Keys.offlineMode) ?? false;
  String get language => _prefs.getString(_Keys.language) ?? 'English';
  String get userName => _prefs.getString(_Keys.userName) ?? 'Ahmed Benali';
  String get userAvatarUrl =>
      _prefs.getString(_Keys.userAvatarUrl) ??
      'https://api.dicebear.com/7.x/avataaars/png?seed=Ahmed%20Benali';

  ThemeMode get themeMode {
    final value = _prefs.getString(_Keys.themeMode) ?? 'system';
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setBiometricsEnabled(bool value) async {
    await _prefs.setBool(_Keys.biometricsEnabled, value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    await _prefs.setBool(_Keys.notificationsEnabled, value);
  }

  Future<void> setOfflineMode(bool value) async {
    await _prefs.setBool(_Keys.offlineMode, value);
  }

  Future<void> setLanguage(String language) async {
    await _prefs.setString(_Keys.language, language);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(_Keys.themeMode, raw);
  }

  Future<void> setUserName(String name) async {
    await _prefs.setString(_Keys.userName, name);
  }

  Future<void> setUserAvatarUrl(String avatarUrl) async {
    await _prefs.setString(_Keys.userAvatarUrl, avatarUrl);
  }
}

class _Keys {
  static const String biometricsEnabled = 'biometricsEnabled';
  static const String notificationsEnabled = 'notificationsEnabled';
  static const String offlineMode = 'offlineMode';
  static const String language = 'language';
  static const String themeMode = 'themeMode';
  static const String userName = 'userName';
  static const String userAvatarUrl = 'userAvatarUrl';
}
