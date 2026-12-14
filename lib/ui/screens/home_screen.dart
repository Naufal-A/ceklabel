import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../models/analysis_result.dart';
import '../../providers/appearance_provider.dart';
import '../../models/scan_mode.dart';
import '../../models/user_profile.dart';
import '../../providers/library_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/scan_provider.dart';
import '../widgets/cl_widgets.dart';
import 'analysis_result_screen.dart';
import 'ask_ai_screen.dart';
import 'profile_preferences_screen.dart';
import 'weak_scan_screen.dart';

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
    // Warna diambil dari palet global, jadi layar ini harus ikut dibangun
    // ulang saat tema berubah.
    ref.watch(darkModeProvider);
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
                  const SizedBox(width: AppSpace.sm),
                  // Pill profil mengambil sisa lebar lalu labelnya membungkus,
                  // jadi header tidak meluap di layar sempit.
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ClSmallButton(
                        label: profileLabel,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ProfilePreferencesScreen(),
                          ),
                        ),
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
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AnalysisResultScreen(
                          result: product.result,
                          savedProductId: product.id,
                        ),
                      ),
                    ),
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
          Positioned.fill(
            child: ColoredBox(
              color: AppColors.canvas.withValues(alpha: 0.4),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.forestBright),
              ),
            ),
          ),
        Positioned(
          right: AppSpace.pageMargin,
          bottom: AppSpace.md,
          child: _AiFab(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AskAiScreen()),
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
        .pickAndAnalyze(
          source: source,
          forceVision: ref.read(scanProvider).forceVision,
        );
    if (!context.mounted) return;

    final scan = ref.read(scanProvider);
    final result = scan.result;

    if (result == null) {
      if (scan.errorMessage == null) return; // pengguna batal memilih foto
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => WeakScanScreen(
            onRetake: () {
              Navigator.of(context).pop();
              _scan(context, ref, ImageSource.camera);
            },
            onGallery: () {
              Navigator.of(context).pop();
              _scan(context, ref, ImageSource.gallery);
            },
          ),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnalysisResultScreen(
          result: result,
          savedProductId: scan.savedProductId,
        ),
      ),
    );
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
              painter: ClDashedBorderPainter(),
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
                          child: Icon(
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
                Icon(
                  Icons.document_scanner,
                  size: 18,
                  color: AppColors.forestBright,
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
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
              ? BorderSide(color: AppColors.forestBright, width: 4)
              : BorderSide.none,
          bottom: top
              ? BorderSide.none
              : BorderSide(color: AppColors.forestBright, width: 4),
          left: left
              ? BorderSide(color: AppColors.forestBright, width: 4)
              : BorderSide.none,
          right: left
              ? BorderSide.none
              : BorderSide(color: AppColors.forestBright, width: 4),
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

class _RecentProductCard extends StatelessWidget {
  const _RecentProductCard({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final SafetyStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Buka hasil analisis $title',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClCard(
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
        ),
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
          child: Icon(Icons.auto_awesome, size: 20, color: AppColors.ink),
        ),
      ),
    );
  }
}
