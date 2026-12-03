/// Konstanta endpoint dan model AI sesuai strategi Hybrid 100% Gratis.
class AiConfig {
  AiConfig._();

  static const String groqChatEndpoint =
      'https://api.groq.com/openai/v1/chat/completions';

  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  // Jalur 1: Text AI (Hasil ML Kit OCR)
  static const String groqTextPrimaryModel = 'openai/gpt-oss-120b';
  static const String geminiTextFallbackModel = 'gemini-3.5-flash-lite';

  // Jalur 2: Vision AI (Tabel Gizi / Teks Melengkung)
  static const String geminiVisionPrimaryModel = 'gemini-3.5-flash-lite';
  static const String groqVisionFallbackModel = 'qwen/qwen3.8-27b';
  static const String geminiVisionEmergencyModel = 'gemini-3.8-flash';

  static const Duration requestTimeout = Duration(seconds: 25);

  static Uri geminiGenerateUri(String model, String apiKey) {
    return Uri.parse('$geminiBaseUrl/$model:generateContent?key=$apiKey');
  }
}
