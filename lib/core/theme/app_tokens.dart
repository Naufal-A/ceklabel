import 'package:material_ui/material_ui.dart';

/// Token desain CekLabel "Botanical Editorial".
/// Diambil langsung dari ceklabel_design_system.md agar UI Flutter
/// identik dengan hasil Google Stitch.
///
/// Nilai warna bisa berganti siang/malam lewat [AppColors.apply]. Karena itu
/// warnanya bukan `const`; pakai `AppColors.x` tanpa kata `const`.
class AppColors {
  AppColors._();

  static bool _dark = false;
  static bool get isDark => _dark;

  static Color canvas = const Color(0xFFFAF7F2); // off-white linen
  static Color canvasWash = const Color(0xFFE4EFE8); // sage ambient wash
  static Color canvasWashSoft = const Color(0xFFEBF4EE); // wash lebih lembut
  static Color ink = const Color(0xFF1F2421); // dark-slate
  static Color inkMuted = const Color(0xFF646A66);

  /// Isi permukaan hijau: tombol, pill aktif, track switch.
  static Color forest = const Color(0xFF1B4332); // safe-emerald / primary

  /// Hijau untuk teks, ikon, dan garis di atas latar gelap.
  static Color forestBright = const Color(0xFF1B4332);

  static Color forestDeep = const Color(0xFF133023);
  static Color sageTint = const Color(0xFFE6F2EB);
  static Color sageBorder = const Color(0xFF9AC4AD);
  static Color acidLime = const Color(0xFFD8EFE2); // acid-lime

  /// Permukaan kartu. Namanya "white" karena di tema terang memang putih.
  static Color white = const Color(0xFFFFFFFF);

  /// Teks dan ikon di atas permukaan hijau gelap.
  static Color onAccent = const Color(0xFFFFFFFF);

  /// Teks dan ikon di atas isi yang terang (pill kuning/merah).
  static Color onBright = const Color(0xFFFFFFFF);

  static Color hairline = const Color(0xFFE5DFD5);
  static Color hairlineSoft = const Color(0xFFD6CFC3);
  static Color linen = const Color(0xFFF2EDE4);
  static Color linenLow = const Color(0xFFF7F3EC);

  static Color terracotta = const Color(0xFFAC462A);
  static Color terracottaTint = const Color(0xFFFCECE7);
  static Color terracottaInk = const Color(0xFF5C1E0E);

  static Color caution = const Color(0xFFB45309);
  static Color cautionTint = const Color(0xFFFEF3C7);
  static Color cautionInk = const Color(0xFF451A03);

  static Color danger = const Color(0xFFB91C1C);
  static Color dangerTint = const Color(0xFFFEE2E2);
  static Color dangerInk = const Color(0xFF450A0A);

  /// Shadow diletakkan hanya di kartu, chip, dan tombol sesuai design system.
  static Color shadowTint = const Color(0x0F1B4332); // 6%
  static Color shadowTintStrong = const Color(0x141B4332); // 8%

  /// Pilih palet terang atau gelap. Panggil sebelum membangun UI.
  static void apply({required bool dark}) {
    _dark = dark;
    if (dark) {
      canvas = const Color(0xFF0B100D);
      canvasWash = const Color(0xFF13211A);
      canvasWashSoft = const Color(0xFF17281F);
      ink = const Color(0xFFE9EFEA);
      inkMuted = const Color(0xFF9FB0A6);
      forest = const Color(0xFF275C43);
      forestBright = const Color(0xFF7EC69E);
      forestDeep = const Color(0xFFA9D6BE);
      sageTint = const Color(0xFF193026);
      sageBorder = const Color(0xFF3E6B54);
      acidLime = const Color(0xFF23402F);
      white = const Color(0xFF1E2823);
      onAccent = const Color(0xFFEAF3EE);
      onBright = const Color(0xFF0B100D);
      hairline = const Color(0xFF3A463F);
      hairlineSoft = const Color(0xFF4A574F);
      linen = const Color(0xFF141B17);
      linenLow = const Color(0xFF17201B);
      terracotta = const Color(0xFFE08A6E);
      terracottaTint = const Color(0xFF3A211A);
      terracottaInk = const Color(0xFFF3C4B4);
      caution = const Color(0xFFD99A2B);
      cautionTint = const Color(0xFF3A2C14);
      cautionInk = const Color(0xFFF5D9A5);
      danger = const Color(0xFFE06A5F);
      dangerTint = const Color(0xFF3A1D1B);
      dangerInk = const Color(0xFFF3B8B3);
      // Bayangan hitam tak terlihat di latar gelap, jadi pakai pendar hijau.
      shadowTint = const Color(0x142F6B50);
      shadowTintStrong = const Color(0x1F2F6B50);
    } else {
      canvas = const Color(0xFFFAF7F2);
      canvasWash = const Color(0xFFE4EFE8);
      canvasWashSoft = const Color(0xFFEBF4EE);
      ink = const Color(0xFF1F2421);
      inkMuted = const Color(0xFF646A66);
      forest = const Color(0xFF1B4332);
      forestBright = const Color(0xFF1B4332);
      forestDeep = const Color(0xFF133023);
      sageTint = const Color(0xFFE6F2EB);
      sageBorder = const Color(0xFF9AC4AD);
      acidLime = const Color(0xFFD8EFE2);
      white = const Color(0xFFFFFFFF);
      onAccent = const Color(0xFFFFFFFF);
      onBright = const Color(0xFFFFFFFF);
      hairline = const Color(0xFFE5DFD5);
      hairlineSoft = const Color(0xFFD6CFC3);
      linen = const Color(0xFFF2EDE4);
      linenLow = const Color(0xFFF7F3EC);
      terracotta = const Color(0xFFAC462A);
      terracottaTint = const Color(0xFFFCECE7);
      terracottaInk = const Color(0xFF5C1E0E);
      caution = const Color(0xFFB45309);
      cautionTint = const Color(0xFFFEF3C7);
      cautionInk = const Color(0xFF451A03);
      danger = const Color(0xFFB91C1C);
      dangerTint = const Color(0xFFFEE2E2);
      dangerInk = const Color(0xFF450A0A);
      shadowTint = const Color(0x0F1B4332);
      shadowTintStrong = const Color(0x141B4332);
    }
  }
}

class AppSpace {
  AppSpace._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double section = 24;
  static const double pageMargin = 20;
}

class AppRadius {
  AppRadius._();

  static const Radius sm = Radius.circular(8);
  static const Radius base = Radius.circular(12);
  static const Radius md = Radius.circular(16);
  static const Radius lg = Radius.circular(24);
  static const Radius xl = Radius.circular(28);

  static const BorderRadius allSm = BorderRadius.all(sm);
  static const BorderRadius allBase = BorderRadius.all(base);
  static const BorderRadius allMd = BorderRadius.all(md);
  static const BorderRadius allLg = BorderRadius.all(lg);
  static const BorderRadius allXl = BorderRadius.all(xl);
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get card => [
    BoxShadow(
      color: AppColors.shadowTint,
      offset: const Offset(0, 4),
      blurRadius: 20,
      spreadRadius: -2,
    ),
  ];

  static List<BoxShadow> get chip => [
    BoxShadow(
      color: AppColors.shadowTintStrong,
      offset: const Offset(0, 2),
      blurRadius: 8,
    ),
  ];
}

/// Skala tipografi dari design system (px → logical).
/// Gaya dibuat ulang tiap akses supaya warnanya ikut tema aktif.
class AppType {
  AppType._();

  static const String headline = 'Fraunces';
  static const String body = 'PlusJakartaSans';
  static const String mono = 'JetBrainsMono';

  static TextStyle get headlineLg => TextStyle(
    fontFamily: headline,
    fontSize: 32,
    height: 38 / 32,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static TextStyle get headlineMobile => TextStyle(
    fontFamily: headline,
    fontSize: 26,
    height: 32 / 26,
    letterSpacing: -0.3,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static TextStyle get titleLg => TextStyle(
    fontFamily: headline,
    fontSize: 20,
    height: 26 / 20,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static TextStyle get titleMd => TextStyle(
    fontFamily: headline,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static TextStyle get bodyMd => TextStyle(
    fontFamily: body,
    fontSize: 14,
    height: 22 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static TextStyle get labelLg => TextStyle(
    fontFamily: body,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static TextStyle get labelMd => TextStyle(
    fontFamily: body,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static TextStyle get monoSm => TextStyle(
    fontFamily: mono,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  static TextStyle get monoMd => TextStyle(
    fontFamily: mono,
    fontSize: 14,
    height: 18 / 14,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
}
