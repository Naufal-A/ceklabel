import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../core/utils/text_normalizer.dart';

/// Hasil ekstraksi OCR lokal dan pencocokan blacklist offline.
class OcrExtraction {
  const OcrExtraction({
    required this.rawText,
    required this.normalizedText,
    required this.blacklistMatches,
  });

  final String rawText;
  final String normalizedText;
  final List<String> blacklistMatches;

  bool get hasReadableText => normalizedText.length >= 12;
}

/// Menjalankan Google ML Kit OCR secara offline dan pre-filter blacklist lokal.
class OcrService {
  OcrService({TextRecognizer? textRecognizer}) : _recognizer = textRecognizer;

  TextRecognizer? _recognizer;

  TextRecognizer get _activeRecognizer =>
      _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);

  Future<OcrExtraction> extractAndFilter({
    required File imageFile,
    required List<String> blacklistKeywords,
  }) async {
    final inputImage = InputImage.fromFile(imageFile);
    final recognized = await _activeRecognizer.processImage(inputImage);
    final normalized = TextNormalizer.cleanOcrText(recognized.text);
    final matches = findBlacklistMatches(normalized, blacklistKeywords);

    return OcrExtraction(
      rawText: recognized.text,
      normalizedText: normalized,
      blacklistMatches: matches,
    );
  }

  /// Pencocokan kata kunci pantangan mutlak secara lokal (case-insensitive,
  /// mendukung word-boundary agar tidak salah cocok pada substring pendek).
  static List<String> findBlacklistMatches(
    String text,
    List<String> blacklistKeywords,
  ) {
    if (text.trim().isEmpty || blacklistKeywords.isEmpty) {
      return const [];
    }

    final lowerText = text.toLowerCase();
    final matched = <String>[];

    for (final keyword in blacklistKeywords) {
      final cleaned = keyword.trim().toLowerCase();
      if (cleaned.isEmpty) continue;

      final escaped = RegExp.escape(cleaned);
      final pattern = RegExp('(^|[^a-z0-9])$escaped([^a-z0-9]|\$)');
      if (pattern.hasMatch(lowerText)) {
        matched.add(keyword.trim());
      }
    }

    return matched.toSet().toList();
  }

  Future<void> dispose() async {
    await _recognizer?.close();
    _recognizer = null;
  }
}
