import 'dart:convert';

/// Parser defensif untuk mengekstrak objek JSON dari respons AI
/// meskipun model membungkus output dalam markdown code fence atau teks tambahan.
class JsonParser {
  JsonParser._();

  static Map<String, dynamic> decodeAiJson(String rawResponse) {
    final cleaned = stripCodeFences(rawResponse).trim();

    try {
      final decoded = jsonDecode(cleaned);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Lanjut ke ekstraksi objek JSON pertama jika ada teks pengantar/penutup.
    }

    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start != -1 && end > start) {
      final candidate = cleaned.substring(start, end + 1);
      final decoded = jsonDecode(candidate);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    }

    throw const FormatException(
      'Respons AI tidak mengandung objek JSON valid.',
    );
  }

  static String stripCodeFences(String text) {
    var result = text.trim();
    if (result.startsWith('```')) {
      result = result.replaceFirst(RegExp(r'^```[a-zA-Z0-9_-]*\s*'), '');
      if (result.endsWith('```')) {
        result = result.substring(0, result.length - 3);
      }
    }
    return result.trim();
  }
}
