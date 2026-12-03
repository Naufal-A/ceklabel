import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Menyediakan akses aman ke variabel environment yang dimuat dari `.env`.
class EnvConfig {
  EnvConfig._();

  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Tetap lanjut jika .env belum diisi saat pengujian/development awal.
    }
  }

  static String get groqApiKey =>
      dotenv.isInitialized ? (dotenv.env['GROQ_API_KEY'] ?? '').trim() : '';

  static String get geminiApiKey =>
      dotenv.isInitialized ? (dotenv.env['GEMINI_API_KEY'] ?? '').trim() : '';

  static bool get hasGroqKey => groqApiKey.isNotEmpty;
  static bool get hasGeminiKey => geminiApiKey.isNotEmpty;
}
