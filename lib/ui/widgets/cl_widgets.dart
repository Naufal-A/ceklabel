import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../models/analysis_result.dart';

/// Kanvas aplikasi: wash sage di bagian atas, linen di bawah, kolom konten
/// maksimal 448px dengan garis hairline kiri-kanan seperti desain Stitch.
class AppCanvas extends StatelessWidget {
  const AppCanvas({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < 448 ? constraints.maxWidth : 448.0;
        return Stack(
          children: [
            // Wash sage yang turun dari atas layar, seperti desain Stitch:
            // radial-gradient(120% 55% at 50% 0%, #E4EFE8 0%, #FAF7F2 68%).
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.34],
                    colors: [AppColors.canvasWash, AppColors.canvas],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -1.05),
                    radius: 1.0,
                    stops: [0, 0.62],
                    colors: [
                      AppColors.canvasWashSoft,
                      AppColors.canvas.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Center(
              child: SizedBox(
                width: width,
                height: constraints.maxHeight,
                // Kolom transparan: wash di belakang tetap terlihat,
                // sama seperti body pada desain Stitch.
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.symmetric(
                      vertical: BorderSide(color: AppColors.hairline),
                    ),
                  ),
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Lama animasi CekLabel. Menjadi nol bila pengguna menyalakan
/// "kurangi gerak" (reduce motion) di setelan HP.
Duration clMotion(BuildContext context, Duration base) {
  return MediaQuery.disableAnimationsOf(context) ? Duration.zero : base;
}

/// Transisi isi tab: konten baru memudar sambil naik sedikit, mengikuti
/// irama pill tab yang meluncur. Berhenti bergerak saat "kurangi gerak" aktif.
class ClTabSwitcher extends StatelessWidget {
  const ClTabSwitcher({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: clMotion(context, const Duration(milliseconds: 240)),
      switchInCurve: const Cubic(0.2, 0, 0, 1),
      switchOutCurve: Curves.easeOut,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) {
        if (reduced) return child;
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.02),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Penanda geser bersama untuk tab: satu kotak yang meluncur ke slot aktif.
/// Letakkan sebagai `Positioned.fill` di dalam `Stack` bar tab, di bawah
/// label, supaya tingginya mengikuti bar. Berhenti bergerak saat
/// "kurangi gerak" aktif.
class ClSlidingMarker extends StatelessWidget {
  const ClSlidingMarker({
    super.key,
    required this.count,
    required this.index,
    required this.decoration,
    this.slotPadding = EdgeInsets.zero,
  });

  final int count;
  final int index;
  final Decoration decoration;
  final EdgeInsets slotPadding;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedAlign(
        duration: clMotion(context, const Duration(milliseconds: 260)),
        curve: const Cubic(0.2, 0, 0, 1),
        alignment: Alignment(count < 2 ? 0 : 2 * index / (count - 1) - 1, 0),
        child: FractionallySizedBox(
          widthFactor: 1 / count,
          child: Padding(
            padding: slotPadding,
            child: SizedBox.expand(child: DecoratedBox(decoration: decoration)),
          ),
        ),
      ),
    );
  }
}

/// Efek tekan "stamp": konten bergeser 2px dan shadow hilang (100ms).
class _StampPress extends StatefulWidget {
  const _StampPress({required this.child, this.onTap, this.semanticLabel});

  final Widget Function(bool pressed) child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<_StampPress> createState() => _StampPressState();
}

class _StampPressState extends State<_StampPress> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!mounted || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(
              _pressed ? 2 : 0,
              _pressed ? 2 : 0,
              0,
            ),
            child: widget.child(_pressed),
          ),
        ),
      ),
    );
  }
}

/// Badge merek "CekLabel" dengan ikon verified_user.
class BrandBadge extends StatelessWidget {
  const BrandBadge({super.key, this.style});

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.acidLime,
        borderRadius: AppRadius.pill,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.chip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_user, size: 20, color: AppColors.ink),
          const SizedBox(width: 4),
          Text('CekLabel', style: style ?? AppType.titleLg),
        ],
      ),
    );
  }
}

/// Label kecil berbingkai (mis. "2 produk", "STEP 1/3").
class ClPill extends StatelessWidget {
  const ClPill(
    this.label, {
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  });

  final String label;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.allSm,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.chip,
      ),
      child: Text(label, style: AppType.monoSm),
    );
  }
}

/// Tombol kecil dengan ikon di kiri/kanan (mis. pill profil di header).
class ClSmallButton extends StatelessWidget {
  const ClSmallButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon = Icons.person,
    this.trailingIcon = Icons.edit,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return _StampPress(
      onTap: onPressed,
      semanticLabel: label,
      child: (pressed) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: pressed ? AppColors.acidLime : AppColors.white,
          borderRadius: AppRadius.pill,
          border: Border.all(color: AppColors.hairline),
          boxShadow: pressed ? null : AppShadows.chip,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 16, color: AppColors.ink),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppType.monoSm,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 4),
              Icon(trailingIcon, size: 16, color: AppColors.ink),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tombol utama (forest) dengan efek stamp.
class ClPrimaryButton extends StatelessWidget {
  const ClPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final child = _StampPress(
      onTap: onPressed,
      semanticLabel: label,
      child: (pressed) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.forest,
          borderRadius: AppRadius.allMd,
          border: Border.all(color: AppColors.hairline),
          boxShadow: pressed ? null : AppShadows.chip,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: AppColors.onAccent),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppType.labelLg.copyWith(color: AppColors.onAccent),
              ),
            ),
          ],
        ),
      ),
    );
    return expanded ? SizedBox(width: double.infinity, child: child) : child;
  }
}

/// Tombol sekunder (putih berbingkai).
class ClSecondaryButton extends StatelessWidget {
  const ClSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final child = _StampPress(
      onTap: onPressed,
      semanticLabel: label,
      child: (pressed) => Container(
        constraints: BoxConstraints(minHeight: 44),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: pressed ? AppColors.acidLime : AppColors.white,
          borderRadius: AppRadius.allMd,
          border: Border.all(color: AppColors.hairline),
          boxShadow: pressed ? null : AppShadows.chip,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: AppColors.ink),
              SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppType.labelLg,
              ),
            ),
          ],
        ),
      ),
    );
    return expanded ? SizedBox(width: double.infinity, child: child) : child;
  }
}

/// Tautan teks bergaris bawah (aksi tersier).
class ClGhostButton extends StatelessWidget {
  const ClGhostButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return _StampPress(
      onTap: onPressed,
      semanticLabel: label,
      child: (pressed) => Container(
        constraints: BoxConstraints(minHeight: 44),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: pressed ? AppColors.acidLime : Colors.transparent,
          borderRadius: AppRadius.allSm,
        ),
        child: Text(
          label,
          style: AppType.labelMd.copyWith(
            color: AppColors.inkMuted,
            decoration: TextDecoration.underline,
            decorationThickness: 2,
          ),
        ),
      ),
    );
  }
}

/// Tombol ikon bulat 44x44 (kembali, simpan) dengan efek stamp.
class ClIconButton extends StatelessWidget {
  const ClIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return _StampPress(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      child: (pressed) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: active || pressed ? AppColors.acidLime : AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.hairline),
          boxShadow: pressed ? null : AppShadows.chip,
        ),
        child: Icon(icon, size: 20, color: AppColors.ink),
      ),
    );
  }
}

/// Garis tepi putus-putus (2px) untuk area panduan / peringatan.
class ClDashedBorderPainter extends CustomPainter {
  ClDashedBorderPainter({Color? color, this.radius = 16})
    : color = color ?? AppColors.hairline;

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    const dash = 6.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(ClDashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Kartu putih dengan radius 24, garis hairline, dan shadow lembut.
class ClCard extends StatelessWidget {
  const ClCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = AppRadius.allLg,
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final BorderRadius radius;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.white,
        borderRadius: radius,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.card,
      ),
      child: child,
    );
    if (onTap == null) return card;
    return _StampPress(onTap: onTap, child: (_) => card);
  }
}

/// Segmented tabs pill (mode scan / kategori profil).
/// Izinkan geser halaman dengan mouse, bukan hanya sentuhan.
class ClSwipeScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.unknown,
  };
}

class ClSegmentedTabs extends StatelessWidget {
  const ClSegmentedTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.fontSize = 13,
    this.semanticLabel,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final double fontSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.linen,
        borderRadius: AppRadius.pill,
        border: Border.all(color: AppColors.hairline),
      ),
      child: Stack(
        children: [
          // Pill aktif yang meluncur ke slot baru.
          Positioned.fill(
            child: ClSlidingMarker(
              count: labels.length,
              index: index,
              decoration: BoxDecoration(
                color: AppColors.acidLime,
                borderRadius: AppRadius.pill,
                border: Border.all(color: AppColors.hairline),
                boxShadow: AppShadows.chip,
              ),
            ),
          ),
          Row(
            children: List.generate(labels.length, (i) {
              final active = i == index;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: active,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      alignment: Alignment.center,
                      child: AnimatedDefaultTextStyle(
                        duration: clMotion(
                          context,
                          const Duration(milliseconds: 180),
                        ),
                        curve: Curves.easeOut,
                        style: TextStyle(
                          fontFamily: AppType.body,
                          fontSize: fontSize,
                          height: 18 / fontSize,
                          fontWeight: FontWeight.w600,
                          color: active ? AppColors.ink : AppColors.inkMuted,
                        ),
                        child: Text(labels[i], textAlign: TextAlign.center),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// Chip filter dengan status terpilih (centang) dan tidak terpilih.
class ClFilterChip extends StatelessWidget {
  const ClFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _StampPress(
      onTap: onTap,
      semanticLabel: label,
      child: (pressed) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.sageTint
              : pressed
              ? AppColors.acidLime
              : AppColors.white,
          borderRadius: AppRadius.pill,
          border: Border.all(color: AppColors.hairline),
          boxShadow: AppShadows.chip,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Icon(Icons.check_circle, size: 18, color: AppColors.forestBright),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppType.labelMd.copyWith(
                color: selected ? AppColors.forestBright : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Switch kecil 48x28 dengan knob 20px.
class ClSwitch extends StatelessWidget {
  const ClSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: semanticLabel,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          width: 48,
          height: 28,
          padding: const EdgeInsets.all(2),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: value ? AppColors.sageTint : AppColors.hairlineSoft,
            borderRadius: AppRadius.pill,
            border: Border.all(color: AppColors.hairline),
          ),
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: value ? AppColors.forestBright : AppColors.inkMuted,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

/// Progress bar langkah onboarding.
class ClStepProgress extends StatelessWidget {
  const ClStepProgress({super.key, required this.value, this.semanticLabel});

  final double value;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      value: '${(value * 100).round()}%',
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: AppRadius.pill,
          border: Border.all(color: AppColors.hairline),
        ),
        child: ClipRRect(
          borderRadius: AppRadius.pill,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.forest,
                border: Border(right: BorderSide(color: AppColors.hairline)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill status analisis: AMAN, WASPADA, HINDARI.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});

  final SafetyStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      SafetyStatus.aman => (AppColors.sageTint, AppColors.forestDeep),
      SafetyStatus.waspada => (AppColors.cautionTint, AppColors.cautionInk),
      SafetyStatus.hindari => (AppColors.dangerTint, AppColors.dangerInk),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pill,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.chip,
      ),
      child: Text(status.wireValue, style: AppType.monoSm.copyWith(color: fg)),
    );
  }
}

/// Tombol bulat AI (auto_awesome) di kanan bawah.
class ClAiFab extends StatelessWidget {
  const ClAiFab({super.key, required this.onTap, this.semanticLabel});

  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return _StampPress(
      onTap: onTap,
      semanticLabel: semanticLabel ?? 'Tanya AI Komposisi',
      child: (pressed) => Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.acidLime,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.hairline),
          boxShadow: pressed ? null : AppShadows.card,
        ),
        child: Icon(Icons.auto_awesome, size: 20, color: AppColors.ink),
      ),
    );
  }
}

/// Bottom navigation 3 tab: Scan, Bandingkan, Tersimpan.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    (Icons.qr_code_scanner, 'Scan'),
    (Icons.compare_arrows, 'Bandingkan'),
    (Icons.bookmark, 'Tersimpan'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 8,
        bottom: 8 + MediaQuery.paddingOf(context).bottom,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final duration = clMotion(context, const Duration(milliseconds: 260));
          const curve = Cubic(0.2, 0, 0, 1);
          return Stack(
            children: [
              // Penanda tab aktif yang meluncur ke tombol yang ditekan.
              Positioned.fill(
                child: ClSlidingMarker(
                  count: _items.length,
                  index: index,
                  slotPadding: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: AppColors.acidLime,
                    borderRadius: AppRadius.allBase,
                    border: Border.all(color: AppColors.hairline),
                    boxShadow: AppShadows.chip,
                  ),
                ),
              ),
              Row(
                children: List.generate(_items.length, (i) {
                  final active = i == index;
                  final (icon, label) = _items[i];
                  final color = active ? AppColors.ink : AppColors.inkMuted;
                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: active,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(i),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 20, color: color),
                              const SizedBox(height: 4),
                              AnimatedDefaultTextStyle(
                                duration: duration,
                                curve: curve,
                                style: AppType.monoSm.copyWith(color: color),
                                child: Text(label),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Kotak input dengan ikon di kiri, radius 12, border hairline.
class ClField extends StatelessWidget {
  const ClField({
    super.key,
    required this.child,
    this.icon,
    this.alignTop = false,
  });

  final Widget child;
  final IconData? icon;
  final bool alignTop;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.allBase,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: alignTop
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Padding(
              padding: EdgeInsets.only(top: alignTop ? 2 : 0),
              child: Icon(icon, size: 18, color: AppColors.ink),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(child: child),
        ],
      ),
    );
  }
}
