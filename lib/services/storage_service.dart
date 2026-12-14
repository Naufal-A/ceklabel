import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/analysis_result.dart';
import '../models/saved_product.dart';
import '../models/user_profile.dart';

/// Mengelola penyimpanan lokal: profil pantangan, bookmark/riwayat,
/// dan cache hasil scan agar pembacaan ulang berjalan instan (0 token).
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _profileKey = 'ceklabel_user_profile_v1';
  static const String _productsKey = 'ceklabel_saved_products_v1';
  static const String _cachePrefix = 'ceklabel_scan_cache_v1_';
  static const String _darkModeKey = 'ceklabel_dark_mode_v1';
  static const int _maxHistoryItems = 100;

  // --- User Profile ---

  UserProfile loadProfile() {
    final raw = _prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) {
      return const UserProfile();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserProfile.fromJson(decoded);
      }
    } catch (_) {
      // Kembalikan profil kosong jika data lokal korup.
    }
    return const UserProfile();
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  // --- Tampilan ---

  bool loadDarkMode() => _prefs.getBool(_darkModeKey) ?? false;

  Future<void> saveDarkMode(bool value) async {
    await _prefs.setBool(_darkModeKey, value);
  }

  // --- Saved Products & History ---

  List<SavedProduct> loadSavedProducts() {
    final raw = _prefs.getString(_productsKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => SavedProduct.fromJson(Map<String, dynamic>.from(e)))
            .toList()
          ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
      }
    } catch (_) {
      // Abaikan jika format tersimpan tidak valid.
    }
    return const [];
  }

  Future<void> saveProducts(List<SavedProduct> products) async {
    final trimmed = products.take(_maxHistoryItems).toList();
    final encoded = jsonEncode(trimmed.map((e) => e.toJson()).toList());
    await _prefs.setString(_productsKey, encoded);
  }

  // --- Instant 0-Token Analysis Cache ---

  AnalysisResult? getCachedAnalysis(String cacheKey) {
    final raw = _prefs.getString('$_cachePrefix$cacheKey');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AnalysisResult.fromJson(
          decoded,
          source: AnalysisSource.cache,
          providerLabel: 'Cache Lokal (0 Token)',
        );
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> cacheAnalysis(String cacheKey, AnalysisResult result) async {
    await _prefs.setString(
      '$_cachePrefix$cacheKey',
      jsonEncode(result.toJson()),
    );
  }

  Future<void> clearAnalysisCache() async {
    final keys = _prefs
        .getKeys()
        .where((key) => key.startsWith(_cachePrefix))
        .toList();
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }
}
