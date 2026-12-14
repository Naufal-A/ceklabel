import 'dart:convert';

import '../../models/analysis_result.dart';
import '../../models/scan_mode.dart';
import '../../models/user_profile.dart';

/// Membangun prompt ringkas dan presisi per domain ScanMode dengan hanya
/// menyertakan potongan profil pengguna yang relevan.
class AiPromptBuilder {
  AiPromptBuilder._();

  static String buildSystemPrompt(ScanMode mode) {
    final domainGuidance = switch (mode) {
      ScanMode.food =>
        '''
Domain: MAKANAN & MINUMAN.
Fokus evaluasi:
- Deteksi alergen yang cocok dengan profil pengguna.
- Deteksi pemicu asam lambung/GERD (kafein, pedas/capsaicin, asam sitrat tinggi, mint, lemak jenuh berlebih) jika profil memiliki sensitivitas lambung.
- Periksa posisi gula, garam/natrium, dan pemanis buatan di 3 komposisi teratas atau nilai gizi tabel.
''',
      ScanMode.skincare =>
        '''
Domain: SKINCARE & KOSMETIK.
Fokus evaluasi:
- Deteksi bahan iritan dan alergen sesuai tipe kulit dan daftar hindari pada profil (misal alcohol denat, fragrance/parfum, SLS, paraben).
- Deteksi potensi komedogenik / penyumbat pori jika profil acne-prone atau fungal acne.
- Beri peringatan interaksi bahan aktif berisiko iritasi (misal Retinol dengan AHA/BHA atau Benzoyl Peroxide).
''',
      ScanMode.medicine =>
        '''
Domain: OBAT RINGAN (OBAT BEBAS / BEBAS TERBATAS / SUPLEMEN).
Fokus evaluasi:
- Identifikasi zat aktif utama dan cek kecocokannya dengan riwayat kondisi pengguna (maag/tukak lambung, hipertensi, gangguan ginjal/hati).
- Cek alergi zat aktif dan risiko duplikasi zat aktif umum.
- Beri peringatan efek kantuk jika profil meminta hindari efek kantuk.
- Sertakan catatan ringan di ringkasan bahwa hasil ini bukan pengganti konsultasi dokter atau apoteker.
''',
    };

    return '''
Anda adalah mesin analisis komposisi produk untuk aplikasi CekLabel.
Tugas Anda adalah mencocokkan komposisi produk terhadap profil personal pengguna.

$domainGuidance

Aturan Wajib:
1. Koreksi Typo OCR Otomatis: Jika teks input berasal dari OCR dan terdapat salah baca ringan (contoh: "Niacinam1de" -> "Niacinamide", "Paracetam0l" -> "Paracetamol"), perbaiki otomatis sebelum mengevaluasi risiko.
2. Gunakan bahasa berbasis pencocokan komposisi terhadap profil pengguna; hindari klaim medis mutlak.
3. Jawab HANYA dalam format JSON valid tanpa markdown fence, tanpa komentar, sesuai skema berikut:
{
  "status": "AMAN | WASPADA | HINDARI",
  "skor": 0-100,
  "ringkasan": "Ringkasan 1 kalimat lugas dalam Bahasa Indonesia.",
  "peringatan": [
    {
      "bahan": "Nama Bahan",
      "level": "WASPADA | HINDARI",
      "alasan": "Alasan spesifik kaitannya dengan profil pengguna."
    }
  ],
  "bahan_aman": ["Bahan 1", "Bahan 2"],
  "nama_produk": "Nama produk yang terbaca di kemasan, atau null bila tidak ada",
  "gizi": {
    "sajian": "Takaran saji, mis. per 1 sajian (28 g)",
    "baris": [
      {"label": "Energi", "nilai": "150 kkal"}
    ]
  }
}

4. Isi "nama_produk" hanya bila nama produk terlihat jelas pada kemasan atau teks. Jika tidak ada, isi null. Jangan mengarang nama merek.
5. Isi "gizi" hanya bila Tabel Informasi Nilai Gizi terbaca (mode makanan/minuman). Pakai baris yang benar-benar terbaca: Energi, Protein, Lemak Total, Lemak Jenuh, Karbohidrat Total, Gula, Natrium. Jika tidak ada tabel gizi, kirim "gizi": {"baris": []}.
''';
  }

  static String buildTextAnalysisPrompt({
    required ScanMode mode,
    required UserProfile profile,
    required String ocrText,
    List<String> localBlacklistMatches = const [],
  }) {
    final profileSlice = jsonEncode(profile.sliceForMode(mode));
    final blacklistNote = localBlacklistMatches.isEmpty
        ? ''
        : '\nPre-filter lokal mendeteksi kecocokan pantangan mutlak: ${localBlacklistMatches.join(', ')}. Pastikan bahan ini dievaluasi sebagai prioritas utama.\n';

    return '''
Mode Aktif: ${mode.label}
Profil Pengguna (khusus mode ${mode.shortLabel}):
$profileSlice
$blacklistNote
Teks Komposisi Hasil OCR:
"""
$ocrText
"""
''';
  }

  static String buildVisionAnalysisPrompt({
    required ScanMode mode,
    required UserProfile profile,
    bool isNutritionTable = false,
  }) {
    final profileSlice = jsonEncode(profile.sliceForMode(mode));
    final tableNote = isNutritionTable
        ? 'Fokus ekstra membaca struktur baris, takaran saji, dan angka pada Tabel Informasi Nilai Gizi dengan akurat. Isi "gizi.baris" dari tabel tersebut.'
        : 'Baca teks komposisi pada kemasan/gambar dengan teliti meskipun melengkung atau kecil. Bila tabel gizi terlihat, isi juga "gizi.baris".';

    return '''
Mode Aktif: ${mode.label}
Profil Pengguna (khusus mode ${mode.shortLabel}):
$profileSlice

Instruksi Gambar:
$tableNote
Evaluasi kecocokan produk pada gambar terhadap profil pengguna dan kembalikan JSON sesuai skema.
''';
  }

  static String buildFollowUpPrompt({
    required ScanMode mode,
    required UserProfile profile,
    required AnalysisResult previousResult,
    required String question,
  }) {
    final profileSlice = jsonEncode(profile.sliceForMode(mode));
    return '''
Anda adalah asisten CekLabel untuk mode ${mode.label}.
Profil Pengguna: $profileSlice
Ringkasan Analisis Sebelumnya: ${jsonEncode(previousResult.toJson())}
${previousResult.extractedText != null ? 'Teks Komposisi: ${previousResult.extractedText}' : ''}

Pertanyaan Lanjutan Pengguna: "$question"

Jawab singkat, jelas, dan lugas dalam 2-3 kalimat Bahasa Indonesia berdasarkan pencocokan komposisi & profil pengguna (bukan klaim medis mutlak).
''';
  }

  /// Tanya jawab tanpa foto label: pengguna mengetik nama produk atau
  /// komposisinya sendiri.
  static String buildManualAskPrompt({
    required ScanMode mode,
    required UserProfile profile,
    required String question,
  }) {
    final profileSlice = jsonEncode(profile.sliceForMode(mode));
    return '''
Anda adalah asisten CekLabel untuk mode ${mode.label}.
Profil Pengguna: $profileSlice

Pengguna tidak memotret label, jadi jawab dari pengetahuan umum tentang produk atau komposisi yang disebut.
Pertanyaan Pengguna: "$question"

Jawab singkat, jelas, dan lugas dalam 2-3 kalimat Bahasa Indonesia berdasarkan profil pengguna (bukan klaim medis mutlak). Jika nama produk tidak dikenali, minta pengguna menuliskan daftar komposisinya.
''';
  }
}
