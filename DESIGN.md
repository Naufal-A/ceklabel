# CekLabel — Design Direction

Arah desain: **Botanical Editorial & Apothecary Wellness** (Google Stitch).

Sumber acuan: `design/stitch/stitch_remix_of_remix_of_ceklabel_onboarding_profile_setup/ceklabel_design_system.md`
dan 15 layar HTML di folder yang sama. Tiket kerja ada di
`docs/tickets/ui-tickets.md`.

## Palet

| Token | Nilai | Pemakaian |
| --- | --- | --- |
| `canvas` | `#FAF7F2` | Latar linen hangat |
| `canvasWash` | `#E4EFE8` | Wash sage radial di atas kanvas |
| `ink` | `#1F2421` | Teks utama |
| `inkMuted` | `#646A66` | Teks sekunder |
| `forest` | `#1B4332` | Aksi utama, status aman |
| `sageTint` | `#E6F2EB` | Chip terpilih, status aman |
| `acidLime` | `#D8EFE2` | Sorotan aktif, badge merek |
| `hairline` | `#E5DFD5` | Garis 1px |
| `terracotta` | `#AC462A` | Aksen editorial |
| `caution` | `#B45309` | Status waspada |
| `danger` | `#B91C1C` | Status hindari |

## Tipografi

- **Fraunces** (500/600) — judul, nama produk, heading seksi.
- **Plus Jakarta Sans** (400/500/600/700) — isi teks dan label.
- **JetBrains Mono** (500/600) — angka, langkah, pill status.

## Bentuk & ruang

- Radius: 8 tag, 12 input, 16 tombol, 24 kartu, 999 pill.
- Grid 4/8px, margin halaman 20px, gutter 4/8/12/16/20, jarak seksi 24.
- Garis hairline 1px + shadow `0 4px 20px -2px rgba(27,67,50,0.06)`.
- Efek tekan "stamp": konten bergeser 2px, shadow hilang, 100ms.

## Aturan

- Satu aksen per layar; hijau hutan untuk aksi, terracotta hanya sebagai aksen.
- Tanpa emoji, tanpa gradient biru-ungu, tanpa glow.
- Ikon Material Symbols yang dipakai desain asli (verified_user, center_focus_weak,
  document_scanner, photo_camera, image, auto_awesome, qr_code_scanner,
  compare_arrows, bookmark).
- Setiap tombol harus punya aksi nyata atau label "Segera hadir".
