import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsService {
  AppSettingsService._();

  static final AppSettingsService instance = AppSettingsService._();

  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);
  final ValueNotifier<bool> offlineMode = ValueNotifier(false);
  SharedPreferences? _preferences;

  Future<void> initialize() async {
    final preferences = await _getPreferences();
    final savedThemeMode = preferences.getString('theme_mode');
    for (final mode in ThemeMode.values) {
      if (mode.name == savedThemeMode) {
        themeMode.value = mode;
        break;
      }
    }

    final isOffline = preferences.getBool('offline_mode') ?? false;
    if (isOffline) {
      await FirebaseFirestore.instance.disableNetwork();
    }
    offlineMode.value = isOffline;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final saved = await (await _getPreferences()).setString(
      'theme_mode',
      mode.name,
    );
    if (!saved) {
      throw StateError('Could not save the theme preference.');
    }
    themeMode.value = mode;
  }

  Future<void> setOfflineMode(bool enabled) async {
    final firestore = FirebaseFirestore.instance;
    if (enabled) {
      await firestore.disableNetwork();
    } else {
      await firestore.enableNetwork();
    }

    final saved = await (await _getPreferences()).setBool(
      'offline_mode',
      enabled,
    );
    if (!saved) {
      if (enabled) {
        await firestore.enableNetwork();
      } else {
        await firestore.disableNetwork();
      }
      throw StateError('Could not save the offline-mode preference.');
    }
    offlineMode.value = enabled;
  }

  Future<SharedPreferences> _getPreferences() async {
    final preferences = _preferences;
    if (preferences != null) return preferences;
    final loadedPreferences = await SharedPreferences.getInstance();
    _preferences = loadedPreferences;
    return loadedPreferences;
  }
}
