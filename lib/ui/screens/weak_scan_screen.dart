import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../providers/appearance_provider.dart';
import '../widgets/cl_widgets.dart';
import 'ask_ai_screen.dart';

/// Layar T05 — label kurang jelas. Ditampilkan saat foto gagal dianalisis
/// agar pengguna mendapat panduan foto ulang, bukan pesan galat mentah.
class WeakScanScreen extends ConsumerWidget {
  const WeakScanScreen({
    super.key,
    required this.onRetake,
    required this.onGallery,
  });

  final VoidCallback onRetake;
  final VoidCallback onGallery;

  static const _tips = [
    (Icons.light_mode, 'Miringkan kemasan sedikit untuk hindari silau lampu'),
    (
      Icons.center_focus_strong,
      'Fokuskan pada paragraf “Komposisi / Ingredients”',
    ),
    (Icons.flashlight_on, 'Nyalakan flash jika pencahayaan ruangan redup'),
  ];

  void _openTyped(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AskAiScreen(manual: true)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(darkModeProvider);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: AppCanvas(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.pageMargin,
                    AppSpace.lg,
                    AppSpace.pageMargin,
                    AppSpace.section,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          ClIconButton(
                            icon: Icons.arrow_back,
                            semanticLabel: 'Kembali ke pemindai',
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cautionTint,
                              borderRadius: AppRadius.pill,
                              border: Border.all(color: AppColors.hairline),
                              boxShadow: AppShadows.chip,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.warning,
                                  size: 14,
                                  color: AppColors.cautionInk,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Perlu Foto Ulang',
                                  style: AppType.monoSm.copyWith(
                                    color: AppColors.cautionInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Text(
                        'Label kurang jelas terbaca',
                        style: AppType.headlineMobile,
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        'Pantulan cahaya menutupi sebagian daftar komposisi '
                        'sehingga AI belum bisa memastikan alergen.',
                        style: AppType.bodyMd.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      ClCard(
                        padding: const EdgeInsets.all(AppSpace.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 192,
                              child: CustomPaint(
                                painter: ClDashedBorderPainter(
                                  color: AppColors.caution,
                                  radius: 16,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpace.lg),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: AppColors.cautionTint,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.hairline,
                                          ),
                                          boxShadow: AppShadows.chip,
                                        ),
                                        child: Icon(
                                          Icons.blur_on,
                                          size: 20,
                                          color: AppColors.cautionInk,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpace.sm),
                                      Text(
                                        'Area teks terdeteksi silau',
                                        textAlign: TextAlign.center,
                                        style: AppType.labelLg,
                                      ),
                                      const SizedBox(height: AppSpace.xs),
                                      Text(
                                        'Dekatkan kamera 10–15 cm ke bagian '
                                        'komposisi',
                                        textAlign: TextAlign.center,
                                        style: AppType.labelMd.copyWith(
                                          color: AppColors.inkMuted,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpace.md),
                            Text(
                              'Tips agar terbaca sempurna',
                              style: AppType.labelMd,
                            ),
                            const SizedBox(height: AppSpace.sm),
                            for (final (icon, text) in _tips) ...[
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
                                      icon,
                                      size: 16,
                                      color: AppColors.forestBright,
                                    ),
                                    const SizedBox(width: AppSpace.sm),
                                    Expanded(
                                      child: Text(text, style: AppType.bodyMd),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpace.sm),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      ClPrimaryButton(
                        label: 'Foto Ulang Sekarang',
                        icon: Icons.photo_camera,
                        onPressed: onRetake,
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Row(
                        children: [
                          Expanded(
                            child: ClSecondaryButton(
                              label: 'Upload Galeri',
                              icon: Icons.image,
                              onPressed: onGallery,
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          Expanded(
                            child: ClSecondaryButton(
                              label: 'Ketik Produk',
                              icon: Icons.edit_note,
                              onPressed: () => _openTyped(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: AppSpace.pageMargin,
                  right: AppSpace.pageMargin,
                  top: AppSpace.sm,
                  bottom: AppSpace.lg + MediaQuery.paddingOf(context).bottom,
                ),
                child: ClGhostButton(
                  label: 'Kembali ke Beranda',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
