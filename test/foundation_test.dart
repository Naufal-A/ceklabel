import 'package:ceklabel/core/utils/json_parser.dart';
import 'package:ceklabel/core/utils/text_normalizer.dart';
import 'package:ceklabel/models/analysis_result.dart';
import 'package:ceklabel/models/scan_mode.dart';
import 'package:ceklabel/models/user_profile.dart';
import 'package:ceklabel/services/ai/ai_prompt_builder.dart';
import 'package:ceklabel/services/ocr_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JsonParser & AnalysisResult', () {
    test('parses clean and markdown-fenced AI JSON into AnalysisResult', () {
      const fenced = '''
```json
{
  "status": "WASPADA",
  "skor": 78,
  "ringkasan": "Aman untuk profil kulit sensitif, namun mengandung pewangi ringan.",
  "peringatan": [
    {
      "bahan": "Fragrance (Parfum)",
      "level": "WASPADA",
      "alasan": "Berpotensi memicu iritasi pada profil kulit sensitifmu."
    }
  ],
  "bahan_aman": ["Aqua", "Glycerin", "Niacinamide"]
}
```
''';

      final map = JsonParser.decodeAiJson(fenced);
      final result = AnalysisResult.fromJson(map, mode: ScanMode.skincare);

      expect(result.status, SafetyStatus.waspada);
      expect(result.skor, 78);
      expect(result.peringatan, hasLength(1));
      expect(result.peringatan.first.bahan, 'Fragrance (Parfum)');
      expect(
        result.bahanAman,
        containsAll(['Aqua', 'Glycerin', 'Niacinamide']),
      );
    });

    test('extracts JSON object when wrapped with conversational text', () {
      const messy =
          'Berikut hasil analisisnya:\n{"status":"HINDARI","skor":120,"ringkasan":"Mengandung kacang.","peringatan":[],"bahan_aman":[]}\nSemoga membantu!';
      final map = JsonParser.decodeAiJson(messy);
      final result = AnalysisResult.fromJson(map, mode: ScanMode.food);

      expect(result.status, SafetyStatus.hindari);
      expect(result.skor, 100); // clamped to 0-100
    });
  });

  group('TextNormalizer & CacheKey', () {
    test('normalizes whitespace and produces distinct keys per profile', () {
      final clean = TextNormalizer.cleanOcrText(
        'Aqua,   Glycerin,\r\n\r\nNiacinamide  ',
      );
      expect(clean, 'Aqua, Glycerin,\nNiacinamide');

      final k1 = TextNormalizer.buildCacheKey(
        modeKey: 'skincare',
        normalizedText: clean,
        profileSignature: 'sig_a',
      );
      final k2 = TextNormalizer.buildCacheKey(
        modeKey: 'skincare',
        normalizedText: clean,
        profileSignature: 'sig_b',
      );
      expect(k1, isNot(equals(k2)));
    });
  });

  group('OcrService Blacklist Matcher', () {
    test('matches exact ingredients case-insensitively without partial false positives', () {
      const text = 'Komposisi: Air, Gula, Kacang Tanah, Ekstrak Malt, Pewarna.';
      final matches = OcrService.findBlacklistMatches(text, [
        'kacang tanah',
        'paracetamol',
        'gula',
      ]);

      expect(matches, containsAll(['kacang tanah', 'gula']));
      expect(matches, isNot(contains('paracetamol')));
    });
  });

  group('AiPromptBuilder Filtered Context', () {
    test('only includes active mode profile slice in prompt', () {
      const profile = UserProfile(
        food: FoodProfile(allergies: ['Kacang']),
        skincare: SkincareProfile(avoidIngredients: ['Fragrance']),
        medicine: MedicineProfile(activeIngredientAllergies: ['Ibuprofen']),
      );

      final skincarePrompt = AiPromptBuilder.buildTextAnalysisPrompt(
        mode: ScanMode.skincare,
        profile: profile,
        ocrText: 'Aqua, Fragrance',
        localBlacklistMatches: const ['Fragrance'],
      );

      expect(skincarePrompt, contains('Fragrance'));
      expect(skincarePrompt, isNot(contains('Kacang')));
      expect(skincarePrompt, isNot(contains('Ibuprofen')));
    });
  });
}
