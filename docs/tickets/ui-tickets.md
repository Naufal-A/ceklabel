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
- [ ] **T04 Home Scanner Hub**
  - Header profil, mode tabs, viewfinder, toggle tabel gizi, tombol foto/galeri,
    "Terakhir Dicek", FAB AI, bottom nav.

## Batch 2 — Alur Scan & Hasil

- [ ] **T05 Scan label kurang jelas** (`scan_label_kurang_jelas`)
- [ ] **T06 Hasil analisis AMAN** (`hasil_analisis_aman`)
- [ ] **T07 Hasil analisis BAHAYA** (`hasil_analisis_bahaya`)
- [ ] **T08 Hasil analisis umum** (`ingredient_analysis_result`)
- [ ] **T09 Tanya AI komposisi** (`tanya_ai_komposisi`)

## Batch 3 — Tersimpan, Profil, Bandingkan

- [ ] **T10 Tersimpan / Saved hub** (`saved_products_profile_hub`)
- [ ] **T11 Tersimpan — Jangan Beli** (`tersimpan_jangan_beli`)
- [ ] **T12 Profil preferensi** (`profil_preferensi`)
- [ ] **T13 Bandingkan produk head-to-head** (`product_comparison_head_to_head`)
- [ ] **T14 Ganti produk pembanding** (`ganti_produk_pembanding_pilihan_1_2`)
- [ ] **T15 Review visual menyeluruh** (`concept_botanical_editorial` sebagai acuan rasa)
