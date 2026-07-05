import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Wrapper autour de [SharedPreferences] centralisant les clés de
/// persistance utilisées par l'application (session, préférences, données).
class StorageService {
  static const _keySessionActive = 'session_active';
  static const _keyBalance = 'balance';
  static const _keyThemeMode = 'theme_mode';
  static const _keyLocale = 'locale';
  static const _keyScannerEnabled = 'scanner_enabled';
  static const _keyTransactions = 'transactions';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> readSessionActive() async {
    final prefs = await _prefs;
    return prefs.getBool(_keySessionActive) ?? false;
  }

  Future<void> writeSessionActive(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keySessionActive, value);
  }

  Future<double?> readBalance() async {
    final prefs = await _prefs;
    return prefs.getDouble(_keyBalance);
  }

  Future<void> writeBalance(double value) async {
    final prefs = await _prefs;
    await prefs.setDouble(_keyBalance, value);
  }

  Future<String?> readThemeMode() async {
    final prefs = await _prefs;
    return prefs.getString(_keyThemeMode);
  }

  Future<void> writeThemeMode(String value) async {
    final prefs = await _prefs;
    await prefs.setString(_keyThemeMode, value);
  }

  Future<String?> readLocale() async {
    final prefs = await _prefs;
    return prefs.getString(_keyLocale);
  }

  Future<void> writeLocale(String value) async {
    final prefs = await _prefs;
    await prefs.setString(_keyLocale, value);
  }

  Future<bool> readScannerEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyScannerEnabled) ?? false;
  }

  Future<void> writeScannerEnabled(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyScannerEnabled, value);
  }

  Future<List<Map<String, dynamic>>?> readTransactions() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyTransactions);
    if (raw == null) return null;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> writeTransactions(List<Map<String, dynamic>> value) async {
    final prefs = await _prefs;
    await prefs.setString(_keyTransactions, jsonEncode(value));
  }

  Future<void> clearSession() async {
    final prefs = await _prefs;
    await prefs.remove(_keySessionActive);
  }
}
