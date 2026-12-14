import 'package:material_ui/material_ui.dart';

/// Token desain CekLabel "Botanical Editorial".
/// Diambil langsung dari ceklabel_design_system.md agar UI Flutter
/// identik dengan hasil Google Stitch.
class AppColors {
  AppColors._();

  static const Color canvas = Color(0xFFFAF7F2); // off-white linen
  static const Color canvasWash = Color(0xFFE4EFE8); // sage ambient wash
  static const Color canvasWashSoft = Color(0xFFEBF4EE); // wash lebih lembut
  static const Color ink = Color(0xFF1F2421); // dark-slate
  static const Color inkMuted = Color(0xFF646A66);

  static const Color forest = Color(0xFF1B4332); // safe-emerald / primary
  static const Color forestDeep = Color(0xFF133023);
  static const Color sageTint = Color(0xFFE6F2EB);
  static const Color sageBorder = Color(0xFF9AC4AD);
  static const Color acidLime = Color(0xFFD8EFE2); // acid-lime

  static const Color white = Color(0xFFFFFFFF);
  static const Color hairline = Color(0xFFE5DFD5);
  static const Color hairlineSoft = Color(0xFFD6CFC3);
  static const Color linen = Color(0xFFF2EDE4);
  static const Color linenLow = Color(0xFFF7F3EC);

  static const Color terracotta = Color(0xFFAC462A);
  static const Color terracottaTint = Color(0xFFFCECE7);
  static const Color terracottaInk = Color(0xFF5C1E0E);

  static const Color caution = Color(0xFFB45309);
  static const Color cautionTint = Color(0xFFFEF3C7);
  static const Color cautionInk = Color(0xFF451A03);

  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerTint = Color(0xFFFEE2E2);
  static const Color dangerInk = Color(0xFF450A0A);

  /// Shadow diletakkan hanya di kartu, chip, dan tombol sesuai design system.
  static const Color shadowTint = Color(0x0F1B4332); // 6%
  static const Color shadowTintStrong = Color(0x141B4332); // 8%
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

  static const List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.shadowTint,
      offset: Offset(0, 4),
      blurRadius: 20,
      spreadRadius: -2,
    ),
  ];

  static const List<BoxShadow> chip = [
    BoxShadow(
      color: AppColors.shadowTintStrong,
      offset: Offset(0, 2),
      blurRadius: 8,
    ),
  ];
}

/// Skala tipografi dari design system (px → logical).
class AppType {
  AppType._();

  static const String headline = 'Fraunces';
  static const String body = 'PlusJakartaSans';
  static const String mono = 'JetBrainsMono';

  static const TextStyle headlineLg = TextStyle(
    fontFamily: headline,
    fontSize: 32,
    height: 38 / 32,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const TextStyle headlineMobile = TextStyle(
    fontFamily: headline,
    fontSize: 26,
    height: 32 / 26,
    letterSpacing: -0.3,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const TextStyle titleLg = TextStyle(
    fontFamily: headline,
    fontSize: 20,
    height: 26 / 20,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const TextStyle titleMd = TextStyle(
    fontFamily: headline,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: body,
    fontSize: 14,
    height: 22 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static const TextStyle labelLg = TextStyle(
    fontFamily: body,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: body,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const TextStyle monoSm = TextStyle(
    fontFamily: mono,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  static const TextStyle monoMd = TextStyle(
    fontFamily: mono,
    fontSize: 14,
    height: 18 / 14,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
}
