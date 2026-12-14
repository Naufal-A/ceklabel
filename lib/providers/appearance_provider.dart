import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_tokens.dart';
import 'app_providers.dart';

/// Pilihan tema gelap. Disimpan lokal, jadi tetap sama saat aplikasi dibuka
/// lagi.
class DarkModeNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(storageServiceProvider).loadDarkMode();

  Future<void> setDark(bool value) async {
    if (state == value) return;
    // Ganti palet dulu, supaya layar yang dibangun ulang langsung dapat
    // warna baru (bukan tertinggal satu frame).
    AppColors.apply(dark: value);
    state = value;
    await ref.read(storageServiceProvider).saveDarkMode(value);
  }

  Future<void> toggle() => setDark(!state);
}

final darkModeProvider = NotifierProvider<DarkModeNotifier, bool>(
  DarkModeNotifier.new,
);
