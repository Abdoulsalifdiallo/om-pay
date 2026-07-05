import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Observer de thème : notifie l'arbre de widgets à chaque changement et
/// persiste le choix de l'utilisateur.
class ThemeController extends ChangeNotifier {
  ThemeController(this._storage);

  final StorageService _storage;

  ThemeMode _mode = ThemeMode.light;
  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> load() async {
    final saved = await _storage.readThemeMode();
    _mode = saved == 'dark' ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    _mode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _storage.writeThemeMode(value ? 'dark' : 'light');
  }
}
