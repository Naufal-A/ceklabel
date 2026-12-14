import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../providers/appearance_provider.dart';
import '../../providers/profile_provider.dart';
import '../widgets/cl_widgets.dart';
import 'profile_setup_screen.dart';

/// T12 — Profil & Preferensi.
class ProfilePreferencesScreen extends ConsumerWidget {
  const ProfilePreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final darkMode = ref.watch(darkModeProvider);
    final pantangan = profile.allPantangan;
    final name = profile.nickname.isEmpty ? 'Tanpa Nama' : profile.nickname;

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
                            semanticLabel: 'Kembali',
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.md,
                              vertical: AppSpace.xs,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.sageTint,
                              borderRadius: AppRadius.pill,
                              border: Border.all(color: AppColors.hairline),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_user,
                                  size: 14,
                                  color: AppColors.forestDeep,
                                ),
                                const SizedBox(width: AppSpace.xs),
                                Text(
                                  '${pantangan.length} Pantangan Aktif',
                                  style: AppType.monoSm.copyWith(
                                    color: AppColors.forestDeep,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Text(
                        'Profil & Preferensi',
                        style: AppType.headlineMobile,
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        'Kelola daftar pantangan pribadimu dan cara AI membaca '
                        'komposisi kemasan.',
                        style: AppType.bodyMd.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      ClCard(
                        padding: const EdgeInsets.all(AppSpace.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.acidLime,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.hairline,
                                    ),
                                  ),
                                  child: Text(
                                    name.substring(0, 1).toUpperCase(),
                                    style: AppType.titleLg.copyWith(
                                      color: AppColors.forestBright,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpace.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(name, style: AppType.titleLg),
                                      const SizedBox(height: AppSpace.xs),
                                      Text(
                                        'Makanan, Skincare & Obat',
                                        style: AppType.labelMd.copyWith(
                                          color: AppColors.inkMuted,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ClSmallButton(
                                  label: 'Ubah',
                                  leadingIcon: Icons.edit,
                                  trailingIcon: null,
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const ProfileSetupScreen(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpace.md),
                            if (pantangan.isEmpty)
                              Text(
                                'Belum ada pantangan. Tambahkan lewat tombol '
                                'Ubah.',
                                style: AppType.labelMd.copyWith(
                                  color: AppColors.inkMuted,
                                  fontWeight: FontWeight.w400,
                                ),
                              )
                            else
                              Wrap(
                                spacing: AppSpace.sm,
                                runSpacing: AppSpace.sm,
                                children: [
                                  for (final item in pantangan)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpace.md,
                                        vertical: AppSpace.xs,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.sageTint,
                                        borderRadius: AppRadius.pill,
                                        border: Border.all(
                                          color: AppColors.hairline,
                                        ),
                                      ),
                                      child: Text(
                                        item,
                                        style: AppType.labelMd.copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.forestDeep,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Text('Preferensi Pemindaian', style: AppType.titleMd),
                      const SizedBox(height: AppSpace.sm),
                      ClCard(
                        padding: const EdgeInsets.all(AppSpace.md),
                        child: Column(
                          children: [
                            _PrefSwitch(
                              title: 'Deteksi Nama Samaran (Alias)',
                              description:
                                  'Tandai istilah seperti whey atau casein '
                                  'sebagai susu',
                              value: profile.aliasDetection,
                              onChanged: (value) => ref
                                  .read(profileProvider.notifier)
                                  .updatePreferences(aliasDetection: value),
                            ),
                            Divider(
                              height: AppSpace.section,
                              color: AppColors.hairline,
                            ),
                            _PrefSwitch(
                              title: 'Peringatan Bentrok Bahan Aktif',
                              description:
                                  'Beri tahu jika bahan skincare atau obat '
                                  'saling bertabrakan',
                              value: profile.conflictAlert,
                              onChanged: (value) => ref
                                  .read(profileProvider.notifier)
                                  .updatePreferences(conflictAlert: value),
                            ),
                            Divider(
                              height: AppSpace.section,
                              color: AppColors.hairline,
                            ),
                            _PrefSwitch(
                              title: 'Mode Gelap',
                              description:
                                  'Pakai latar gelap supaya mata lebih nyaman '
                                  'di malam hari',
                              value: darkMode,
                              onChanged: (value) => ref
                                  .read(darkModeProvider.notifier)
                                  .setDark(value),
                            ),
                          ],
                        ),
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
                child: ClPrimaryButton(
                  label: 'Simpan & Lanjut Pindai',
                  icon: Icons.qr_code_scanner,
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

class _PrefSwitch extends StatelessWidget {
  const _PrefSwitch({
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppType.labelMd),
              const SizedBox(height: AppSpace.xs),
              Text(
                description,
                style: AppType.labelMd.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.md),
        ClSwitch(value: value, onChanged: onChanged, semanticLabel: title),
      ],
    );
  }
}
