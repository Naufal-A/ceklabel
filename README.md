# CekLabel

**CekLabel** adalah aplikasi mobile berbasis Flutter untuk memindai dan menganalisis label komposisi produk (**Makanan & Minuman**, **Skincare**, dan **Obat Ringan**) secara cerdas menggunakan pendekatan **Hybrid AI Pipeline** (ML Kit OCR lokal + Text/Vision AI) yang dipersonalisasi sesuai profil pantangan pengguna.

---

## Tentang Aplikasi

CekLabel membantu pengguna memeriksa keamanan bahan pada kemasan produk sebelum dikonsumsi atau digunakan. Aplikasi ini mendukung tiga mode pemindaian:

1. **Makanan & Minuman (`food`)** — Mendeteksi alergen, sensitivitas lambung (maag/GERD), pantangan diet, serta kandungan gula/gizi.
2. **Skincare (`skincare`)** — Menganalisis kesesuaian bahan aktif dengan tipe kulit, potensi komedogenik, serta bahan yang harus dihindari.
3. **Obat Ringan (`medicine`)** — Memeriksa zat aktif, potensi efek samping (misal kantuk), aturan konsumsi, dan risiko duplikasi zat aktif.

### Fitur Utama
- **Hybrid Scan Pipeline**: Menggabungkan ekstraksi teks offline (**Google ML Kit Text Recognition**) dengan **Text AI** (Jalur 1) dan **Vision AI** (Jalur 2) untuk tabel gizi atau kemasan melengkung/sulit terbaca.
- **Profil Pantangan Personal**: Pengguna dapat mengatur daftar alergi, sensitivitas, dan *custom blacklist* per domain.
- **Pre-filter Blacklist Lokal**: Pencocokan kata kunci pantangan dilakukan secara lokal sebelum memanggil AI.
- **Cache Lokal Instan (0 Token)**: Hasil analisis disimpan berdasarkan hash teks komposisi dan *signature* profil sehingga pemindaian ulang berjalan instan tanpa memanggil API.
- **Riwayat & Bookmark**: Menyimpan hasil scan ke kategori *Daftar Produk Aman*, *Daftar Hindari*, atau *Riwayat Scan* (maksimal 100 item).

---

## Arsitektur & Struktur File

Aplikasi ini menggunakan arsitektur berlapis (*layered architecture*) dengan **Riverpod** sebagai *state management* dan pemisahan yang jelas antara **UI/State (`providers`)**, **Business Logic (`services`)**, **Data Models (`models`)**, dan **Konfigurasi/Utilitas (`core`)**.

```text
lib/
├── main.dart                          # Entry point aplikasi & inisialisasi env/storage
├── core/
│   ├── config/
│   │   ├── ai_config.dart             # Konstanta endpoint & model AI (Groq & Gemini)
│   │   └── env_config.dart            # Loader environment variable (.env)
│   ├── theme/
│   │   └── app_theme.dart             # Konfigurasi tema & palet warna aplikasi
│   └── utils/
│       ├── json_parser.dart           # Parser & sanitizer JSON dari respons AI
│       └── text_normalizer.dart       # Normalisasi teks OCR & pembentuk cache key
├── models/
│   ├── analysis_result.dart           # Model hasil analisis (Unified JSON Schema)
│   ├── saved_product.dart             # Model produk tersimpan & kategori bookmark
│   ├── scan_mode.dart                 # Enum mode scan (food, skincare, medicine)
│   └── user_profile.dart              # Model profil pantangan pengguna per domain
├── providers/
│   ├── app_providers.dart             # Provider global (StorageService, Pipeline, dll.)
│   ├── library_provider.dart          # State management riwayat & bookmark produk
│   ├── profile_provider.dart          # State management profil pantangan pengguna
│   └── scan_provider.dart             # State management proses scan & hasil analisis
└── services/
    ├── image_service.dart             # Pengambilan, crop, dan kompresi gambar
    ├── ocr_service.dart               # Ekstraksi teks offline via ML Kit & filter blacklist
    ├── scan_pipeline_service.dart     # Orkestrator pipeline Hybrid (Kompresi -> Cache -> OCR/Vision)
    ├── storage_service.dart           # Persistensi lokal menggunakan SharedPreferences
    └── ai/
        ├── ai_prompt_builder.dart     # Pembentuk system & user prompt sesuai mode & profil
        ├── ai_router_service.dart     # Router Jalur 1 (Text AI) & Jalur 2 (Vision AI) + fallback
        ├── gemini_client.dart         # HTTP client untuk Google Gemini API
        └── groq_client.dart           # HTTP client untuk Groq API (OpenAI-compatible)

test/
├── foundation_test.dart               # Unit test normalisasi teks, parser JSON, model, & storage
└── widget_test.dart                   # Widget test dasar aplikasi
```

---

## API yang Tersedia

CekLabel tidak menggunakan backend server tersendiri, melainkan berkomunikasi langsung dengan layanan AI eksternal melalui `AiRouterService` dengan mekanisme **fallback otomatis** antar provider:

### 1. Endpoint Eksternal (`AiConfig`)
- **Groq Chat Completions API**
  - Endpoint: `https://api.groq.com/openai/v1/chat/completions`
  - Autentikasi: Bearer Token (`GROQ_API_KEY`)
- **Google Gemini API**
  - Base URL: `https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={GEMINI_API_KEY}`
  - Autentikasi: API Key (`GEMINI_API_KEY`)

### 2. Routing & Fallback AI (`AiRouterService`)
- **Jalur 1 — Text AI** (digunakan saat OCR lokal berhasil membaca teks komposisi):
  1. Utama: Groq (`openai/gpt-oss-120b`)
  2. Cadangan: Gemini (`gemini-3.5-flash-lite`)
- **Jalur 2 — Vision AI** (digunakan saat mode *Cek Tabel Gizi* aktif atau teks OCR gagal terbaca):
  1. Utama: Gemini (`gemini-3.5-flash-lite`)
  2. Cadangan: Groq (`qwen/qwen3.8-27b`)
  3. Darurat: Gemini (`gemini-3.8-flash`)
- Timeout request: `25 detik` per panggilan.

### 3. Unified Response Schema (`AnalysisResult`)
Seluruh respons AI (Text maupun Vision) dinormalisasi ke skema JSON berikut:
```json
{
  "status": "AMAN | WASPADA | HINDARI",
  "skor": 85,
  "ringkasan": "Ringkasan singkat hasil analisis",
  "peringatan": [
    {
      "bahan": "Nama Bahan",
      "level": "WASPADA | HINDARI",
      "alasan": "Alasan risiko berdasarkan profil pengguna"
    }
  ],
  "bahanAman": ["Air", "Gliserin"]
}
```

---

## Schema Database (Penyimpanan Lokal)

Penyimpanan data menggunakan **SharedPreferences** (key-value lokal berbasis JSON) yang dikelola oleh `StorageService`:

| Key | Tipe Data | Deskripsi |
| :--- | :--- | :--- |
| `ceklabel_user_profile_v1` | JSON Object (`UserProfile`) | Menyimpan preferensi pantangan pengguna untuk `food`, `skincare`, dan `medicine` (alergi, sensitivitas lambung, diet, tipe kulit, bahan dihindari, dan `customBlacklist`). |
| `ceklabel_saved_products_v1` | JSON Array (`List<SavedProduct>`) | Menyimpan daftar produk hasil scan (maksimal 100 item, diurutkan terbaru). Setiap item berisi `id`, `name`, `mode`, `result` (`AnalysisResult`), `savedAt` (ISO-8601), `category` (`safe` \| `avoid` \| `history`), dan opsional `imagePath`. |
| `ceklabel_scan_cache_v1_<cacheKey>` | JSON Object (`AnalysisResult`) | Cache hasil analisis instan (0 token). `cacheKey` dibentuk dari kombinasi `modeKey`, teks OCR yang telah dinormalisasi, dan `profileSignature`. |

---

## Technology Stack & Library

- **Framework**: Flutter
- **Bahasa**: Dart (SDK `^3.14.0`)
- **State Management**: `flutter_riverpod` (`^3.5.0`)
- **UI & Icons**: `material_ui` (`^1.1.0`), `cupertino_icons` (`^1.0.8`)
- **OCR (On-Device)**: `google_mlkit_text_recognition` (`^1.0.3`)
- **Pemrosesan Gambar**: `image_picker` (`^1.2.4`), `image_cropper` (`^14.0.0`), `flutter_image_compress` (`^2.5.1`)
- **Networking & Config**: `http` (`^1.6.0`), `flutter_dotenv` (`^6.0.2`)
- **Penyimpanan Lokal & Utilitas**: `shared_preferences` (`^2.5.6`), `path_provider` (`^2.1.6`), `crypto` (`^3.0.8`)
- **Testing & Linting**: `flutter_test`, `flutter_lints` (`^6.0.0`)

---

## Cara Setup Project

1. **Pastikan Flutter SDK terpasang** (Dart SDK `^3.14.0`). Cek dengan:
   ```bash
   flutter doctor
   ```
2. **Install seluruh dependencies**:
   ```bash
   flutter pub get
   ```
3. **Konfigurasi Environment Variables**:
   Salin file `.env.example` menjadi `.env` di root project, lalu isi API key yang diperlukan:
   ```env
   # Groq API Key (https://console.groq.com/keys)
   GROQ_API_KEY=your_groq_api_key_here

   # Google AI Studio / Gemini API Key (https://aistudio.google.com/apikey)
   GEMINI_API_KEY=your_gemini_api_key_here
   ```

---

## Cara Run Aplikasi

Jalankan aplikasi pada emulator atau perangkat fisik (Android/iOS) yang sudah terhubung:

```bash
flutter run
```

Untuk memilih perangkat tertentu:
```bash
flutter devices
flutter run -d <device_id>
```

---

## Cara Test Aplikasi

Jalankan seluruh unit test dan widget test menggunakan perintah:

```bash
flutter test
```

Untuk menjalankan file test tertentu:
```bash
flutter test test/foundation_test.dart
flutter test test/widget_test.dart
```
