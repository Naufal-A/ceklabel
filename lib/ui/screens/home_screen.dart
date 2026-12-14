import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../models/analysis_result.dart';
import '../../models/scan_mode.dart';
import '../../models/user_profile.dart';
import '../../providers/library_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/scan_provider.dart';
import '../widgets/cl_widgets.dart';
import 'coming_soon_page.dart';
import 'profile_setup_screen.dart';

/// Home / Scanner Hub — layar utama pemindaian.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _modeLabels = ['Makanan', 'Skincare', 'Obat Ringan'];

  int _pantanganCount(UserProfile profile) {
    return profile.food.allergies.length +
        profile.food.dietRestrictions.length +
        profile.food.stomachSensitivities.length +
        profile.skincare.avoidIngredients.length +
        profile.skincare.skinTypes.length +
        profile.medicine.activeIngredientAllergies.length +
        profile.medicine.conditions.length;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scan = ref.watch(scanProvider);
    final profile = ref.watch(profileProvider);
    final library = ref.watch(libraryProvider);
    final recent = library.products.take(2).toList();
    final count = _pantanganCount(profile);
    final profileLabel = profile.nickname.isNotEmpty
        ? '${profile.nickname} • $count Pantangan'
        : count > 0
        ? '$count Pantangan'
        : 'Atur Profil';

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.pageMargin,
            AppSpace.lg,
            AppSpace.pageMargin,
            96,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const BrandBadge(),
                  const Spacer(),
                  ClSmallButton(
                    label: profileLabel,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ProfileSetupScreen(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.lg),
              ClSegmentedTabs(
                labels: _modeLabels,
                index: scan.activeMode.index,
                onChanged: (i) =>
                    ref.read(scanProvider.notifier).setMode(ScanMode.values[i]),
                semanticLabel: 'Mode pemindaian',
              ),
              const SizedBox(height: AppSpace.md),
              _ViewfinderCard(
                nutritionMode: scan.forceVision,
                onToggleNutrition: (value) =>
                    ref.read(scanProvider.notifier).setForceVision(value),
                onCamera: () => _scan(context, ref, ImageSource.camera),
                onGallery: () => _scan(context, ref, ImageSource.gallery),
              ),
              const SizedBox(height: AppSpace.lg),
              Row(
                children: [
                  Text('Terakhir Dicek', style: AppType.titleMd),
                  const Spacer(),
                  ClPill('${library.products.length} produk'),
                ],
              ),
              const SizedBox(height: AppSpace.sm),
              if (recent.isEmpty)
                const _EmptyRecent()
              else
                for (final product in recent) ...[
                  _RecentProductCard(
                    title: product.name,
                    subtitle:
                        '${product.mode.shortLabel} • ${product.result.ringkasan}',
                    status: product.result.status,
                  ),
                  const SizedBox(height: AppSpace.sm),
                ],
              if (scan.errorMessage != null) ...[
                const SizedBox(height: AppSpace.sm),
                Text(
                  scan.errorMessage!,
                  style: AppType.labelMd.copyWith(color: AppColors.danger),
                ),
              ],
            ],
          ),
        ),
        if (scan.isLoading)
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x66FAF7F2),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.forest),
              ),
            ),
          ),
        Positioned(
          right: AppSpace.pageMargin,
          bottom: AppSpace.md,
          child: _AiFab(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  backgroundColor: AppColors.canvas,
                  body: AppCanvas(
                    child: ComingSoonPage(
                      title: 'Tanya AI Komposisi',
                      description:
                          'Tanya jawab komposisi setelah scan. Tiket T09 di '
                          'docs/tickets/ui-tickets.md.',
                      ticket: 'T09',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _scan(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    await ref
        .read(scanProvider.notifier)
        .pickAndAnalyze(source: source, forceVision: false);
    if (!context.mounted) return;
    final error = ref.read(scanProvider).errorMessage;
    final result = ref.read(scanProvider).result;
    if (result == null && error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Scan gagal: $error'),
          backgroundColor: AppColors.ink,
        ),
      );
      return;
    }
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${result.status.wireValue} • ${result.skor}/100 — ${result.ringkasan}',
          ),
          backgroundColor: AppColors.forest,
        ),
      );
    }
  }
}

class _ViewfinderCard extends StatelessWidget {
  const _ViewfinderCard({
    required this.nutritionMode,
    required this.onToggleNutrition,
    required this.onCamera,
    required this.onGallery,
  });

  final bool nutritionMode;
  final ValueChanged<bool> onToggleNutrition;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    return ClCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        children: [
          SizedBox(
            height: 224,
            child: CustomPaint(
              painter: const _DashedBorderPainter(),
              child: Stack(
                children: [
                  const Positioned(
                    top: AppSpace.md,
                    left: AppSpace.md,
                    child: _Corner(top: true, left: true),
                  ),
                  const Positioned(
                    top: AppSpace.md,
                    right: AppSpace.md,
                    child: _Corner(top: true, left: false),
                  ),
                  const Positioned(
                    bottom: AppSpace.md,
                    left: AppSpace.md,
                    child: _Corner(top: false, left: true),
                  ),
                  const Positioned(
                    bottom: AppSpace.md,
                    right: AppSpace.md,
                    child: _Corner(top: false, left: false),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.acidLime,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.hairline),
                            boxShadow: AppShadows.chip,
                          ),
                          child: const Icon(
                            Icons.center_focus_weak,
                            size: 20,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: AppSpace.sm),
                        SizedBox(
                          width: 300,
                          child: Text(
                            'Arahkan ke daftar komposisi kemasan',
                            textAlign: TextAlign.center,
                            style: AppType.bodyMd,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: AppRadius.allBase,
              border: Border.all(color: AppColors.hairline),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.document_scanner,
                  size: 18,
                  color: AppColors.forest,
                ),
                const SizedBox(width: AppSpace.sm),
                const Expanded(
                  child: Text(
                    'Mode Tabel Nilai Gizi (Vision AI)',
                    style: AppType.labelMd,
                  ),
                ),
                ClSwitch(
                  value: nutritionMode,
                  onChanged: onToggleNutrition,
                  semanticLabel: 'Mode Tabel Nilai Gizi',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: ClPrimaryButton(
                  label: 'Ambil Foto',
                  icon: Icons.photo_camera,
                  onPressed: onCamera,
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: ClSecondaryButton(
                  label: 'Upload Galeri',
                  icon: Icons.image,
                  onPressed: onGallery,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  const _Corner({required this.top, required this.left});

  final bool top;
  final bool left;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        border: Border(
          top: top
              ? const BorderSide(color: AppColors.forest, width: 4)
              : BorderSide.none,
          bottom: top
              ? BorderSide.none
              : const BorderSide(color: AppColors.forest, width: 4),
          left: left
              ? const BorderSide(color: AppColors.forest, width: 4)
              : BorderSide.none,
          right: left
              ? BorderSide.none
              : const BorderSide(color: AppColors.forest, width: 4),
        ),
        borderRadius: BorderRadius.only(
          topLeft: top && left ? AppRadius.sm : Radius.zero,
          topRight: top && !left ? AppRadius.sm : Radius.zero,
          bottomLeft: !top && left ? AppRadius.sm : Radius.zero,
          bottomRight: !top && !left ? AppRadius.sm : Radius.zero,
        ),
      ),
    );
  }
}

/// Bingkai putus-putus (2px) untuk area viewfinder.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.hairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    final path = Path()..addRRect(rrect);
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
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => false;
}

class _RecentProductCard extends StatelessWidget {
  const _RecentProductCard({
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final String title;
  final String subtitle;
  final SafetyStatus status;

  @override
  Widget build(BuildContext context) {
    return ClCard(
      padding: const EdgeInsets.all(AppSpace.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppType.titleMd),
                const SizedBox(height: AppSpace.xs),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.labelMd.copyWith(
                    color: AppColors.inkMuted,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          StatusPill(status),
        ],
      ),
    );
  }
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent();

  @override
  Widget build(BuildContext context) {
    return ClCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Belum ada produk dicek', style: AppType.titleMd),
          const SizedBox(height: AppSpace.xs),
          Text(
            'Hasil scan pertamamu akan muncul di sini.',
            style: AppType.labelMd.copyWith(
              color: AppColors.inkMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiFab extends StatelessWidget {
  const _AiFab({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Tanya AI Komposisi',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.acidLime,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.hairline),
            boxShadow: AppShadows.card,
          ),
          child: const Icon(Icons.auto_awesome, size: 20, color: AppColors.ink),
        ),
      ),
    );
  }
}
