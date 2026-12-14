# Tiket UI CekLabel (Stitch → Flutter)

Sumber desain: `design/stitch/stitch_remix_of_remix_of_ceklabel_onboarding_profile_setup/`
(15 layar HTML + `ceklabel_design_system.md`).

Aturan kerja: satu sesi = satu batch tiket. Selesai batch → `flutter analyze`,
cek visual, commit, push. Batch berikutnya lanjut dari tiket yang belum dicentang.

## Batch 1 — Fondasi & Shell

- [x] **T01 Design tokens & font**
  - Token warna, spacing, radius, shadow, tipografi dari design system.
  - Font Fraunces, Plus Jakarta Sans, JetBrains Mono dibundel di `assets/fonts`.
  - `AppTheme` memakai token (bukan `ColorScheme.fromSeed`).
- [x] **T02 Komponen dasar**
  - Kanvas gradien sage→linen, kolom 448px dengan garis hairline.
  - Brand badge, pill, kartu, tombol stamp-press, segmented tabs,
    filter chip, toggle, progress step, status pill, bottom nav.
- [x] **T03 Profil Setup (Atur Pantanganmu)**
  - Layar `atur_pantanganmu_setup_profil` + tab skincare & obat
    (mencakup `atur_pantanganmu_skincare`, `atur_pantanganmu_obat` dalam satu layar).
  - Nama panggilan, chip pantangan per domain, keluhan tambahan, simpan/lewati.
- [x] **T04 Home Scanner Hub**
  - Header profil, mode tabs, viewfinder, toggle tabel gizi, tombol foto/galeri,
    "Terakhir Dicek", FAB AI, bottom nav.

## Batch 2 — Alur Scan & Hasil

- [x] **T05 Scan label kurang jelas** (`scan_label_kurang_jelas`)
  - `lib/ui/screens/weak_scan_screen.dart`: pill "Perlu Foto Ulang", judul,
    bingkai putus-putus amber, 3 tips, tombol foto ulang / galeri / ketik produk.
  - Muncul saat pipeline gagal membaca label (bukan SnackBar galat mentah).
- [x] **T06 Hasil analisis AMAN** (`hasil_analisis_aman`)
- [x] **T07 Hasil analisis BAHAYA** (`hasil_analisis_bahaya`)
- [x] **T08 Hasil analisis umum** (`ingredient_analysis_result`)
  - Satu layar `lib/ui/screens/analysis_result_screen.dart`, tema mengikuti
    status: AMAN (sage), WASPADA (amber), HINDARI (crimson).
  - Kartu ringkasan skor, kartu bahan berborder 2px, akordeon bahan aman,
    chip pertanyaan lanjutan, footer Bandingkan / Simpan.
  - Tombol Ambil Foto & Upload Galeri di home membuka layar ini.
- [x] **T09 Tanya AI komposisi** (`tanya_ai_komposisi`)
  - `lib/ui/screens/ask_ai_screen.dart`: header dengan pill mode dan tombol
    obrolan baru, kartu konteks produk (skor + ringkasan profil), panel
    "Pilih Riwayat", gelembung pertanyaan, kartu jawaban CekLabel AI, chip
    pertanyaan cepat, dan kolom ketik.
  - Dipakai dari FAB di Scan, Bandingkan, Tersimpan, chip di layar hasil, dan
    tombol "Ketik Produk" di layar label kurang jelas.
  - Jawaban memakai `ScanNotifier.askFollowUp` yang sudah ada.

## Batch 3 — Tersimpan, Profil, Bandingkan

- [x] **T10 Tersimpan / Saved hub** (`saved_products_profile_hub`)
  - `lib/ui/screens/saved_screen.dart`: judul + chip Edit Profil, dua tab
    (Produk Aman / Jangan Beli) dengan jumlah, kartu produk, FAB AI.
  - Tombol bookmark menghapus produk dari Tersimpan (kembali ke riwayat).
- [x] **T11 Tersimpan — Jangan Beli** (`tersimpan_jangan_beli`)
  - Tab kedua di layar yang sama: kartu berborder 2px crimson, alasan singkat,
    pill HINDARI.
- [x] **T12 Profil preferensi** (`profil_preferensi`)
  - `lib/ui/screens/profile_preferences_screen.dart`: pill jumlah pantangan,
    kartu profil (inisial, nama, chip pantangan, tombol Ubah), dua switch
    preferensi yang tersimpan di profil, footer Simpan & Lanjut Pindai.
- [x] **T13 Bandingkan produk head-to-head** (`product_comparison_head_to_head`)
  - `lib/ui/screens/compare_screen.dart`: tab mode, dua kartu Pilihan 1/2,
    tabel tiga baris (peringatan bahan, skor, bahan aman), Kesimpulan AI.
- [x] **T14 Ganti produk pembanding** (`ganti_produk_pembanding_pilihan_1_2`)
  - `lib/ui/screens/compare_picker_screen.dart`: tab slot, banner produk aktif,
    pencarian, daftar produk per mode, tombol Terapkan ke Pilihan N.
  - Slot perbandingan disimpan per mode di `LibraryState.compareByMode`.
- [ ] **T15 Review visual menyeluruh** (`concept_botanical_editorial` sebagai acuan rasa)
