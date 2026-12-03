import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Utilitas untuk membersihkan teks hasil OCR dan membentuk cache key deterministik.
class TextNormalizer {
  TextNormalizer._();

  /// Membersihkan spasi berlebih dan karakter kontrol tanpa mengubah isi komposisi.
  static String cleanOcrText(String rawText) {
    return rawText
        .replaceAll(RegExp(r'\r\n|\r'), '\n')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{2,}'), '\n')
        .trim();
  }

  /// Menghasilkan hash SHA-256 sebagai kunci cache lokal berdasarkan mode,
  /// teks komposisi yang dinormalisasi, dan hash profil aktif.
  static String buildCacheKey({
    required String modeKey,
    required String normalizedText,
    required String profileSignature,
  }) {
    final canonical =
        '$modeKey|${normalizedText.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim()}|$profileSignature';
    final digest = sha256.convert(utf8.encode(canonical));
    return digest.toString();
  }
}
