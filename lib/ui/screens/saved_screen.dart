import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../models/analysis_result.dart';
import '../../models/saved_product.dart';
import '../../providers/appearance_provider.dart';
import '../../providers/library_provider.dart';
import '../widgets/cl_widgets.dart';
import 'analysis_result_screen.dart';
import 'ask_ai_screen.dart';
import 'profile_preferences_screen.dart';

/// Tersimpan (T10 Produk Aman, T11 Jangan Beli).
/// Dua tab berada di satu layar, seperti desain Stitch.
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  final PageController _pages = PageController();
  int _tab = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int value) {
    if (value == _tab) return;
    setState(() => _tab = value);
    if (!_pages.hasClients) return;
    _pages.animateToPage(
      value,
      duration: clMotion(context, const Duration(milliseconds: 280)),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(darkModeProvider);
    final library = ref.watch(libraryProvider);
    final safe = library.safeProducts;
    final avoid = library.avoidProducts;

    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.pageMargin,
                AppSpace.lg,
                AppSpace.pageMargin,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text('Tersimpan', style: AppType.titleLg),
                      const Spacer(),
                      ClSmallButton(
                        label: 'Edit Profil',
                        leadingIcon: Icons.person,
                        trailingIcon: null,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ProfilePreferencesScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  ClSegmentedTabs(
                    labels: [
                      'Produk Aman (${safe.length})',
                      'Jangan Beli (${avoid.length})',
                    ],
                    index: _tab,
                    onChanged: _goTo,
                    semanticLabel: 'Filter produk tersimpan',
                  ),
                  const SizedBox(height: AppSpace.md),
                ],
              ),
            ),
            Expanded(
              // Geser kiri/kanan untuk pindah tab, sama seperti tab bawah.
              child: ScrollConfiguration(
                behavior: ClSwipeScrollBehavior(),
                child: PageView(
                  controller: _pages,
                  onPageChanged: (value) => setState(() => _tab = value),
                  children: [
                    _SavedList(
                      items: safe,
                      isAvoid: false,
                      onOpen: _open,
                      onRemove: _remove,
                    ),
                    _SavedList(
                      items: avoid,
                      isAvoid: true,
                      onOpen: _open,
                      onRemove: _remove,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Positioned(
          right: AppSpace.pageMargin,
          bottom: AppSpace.md,
          child: ClAiFab(
            semanticLabel: 'Tanya AI tentang produk tersimpan',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AskAiScreen()),
            ),
          ),
        ),
      ],
    );
  }

  void _open(SavedProduct product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnalysisResultScreen(
          result: product.result,
          savedProductId: product.id,
        ),
      ),
    );
  }

  Future<void> _remove(SavedProduct product) async {
    await ref
        .read(libraryProvider.notifier)
        .setBookmarkCategory(product.id, BookmarkCategory.history);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} dihapus dari Tersimpan'),
        backgroundColor: AppColors.ink,
      ),
    );
  }
}

/// Isi satu tab: daftar produk yang bisa digulir sendiri.
class _SavedList extends StatelessWidget {
  const _SavedList({
    required this.items,
    required this.isAvoid,
    required this.onOpen,
    required this.onRemove,
  });

  final List<SavedProduct> items;
  final bool isAvoid;
  final ValueChanged<SavedProduct> onOpen;
  final ValueChanged<SavedProduct> onRemove;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.pageMargin,
        AppSpace.xs,
        AppSpace.pageMargin,
        96,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (items.isEmpty)
            _EmptyTab(isAvoid: isAvoid)
          else
            for (final product in items) ...[
              _SavedCard(
                product: product,
                onOpen: () => onOpen(product),
                onRemove: () => onRemove(product),
              ),
              const SizedBox(height: AppSpace.sm),
            ],
        ],
      ),
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({
    required this.product,
    required this.onOpen,
    required this.onRemove,
  });

  final SavedProduct product;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final result = product.result;
    final isAvoid = result.status == SafetyStatus.hindari;
    final (pillBg, pillFg) = switch (result.status) {
      SafetyStatus.aman => (AppColors.sageTint, AppColors.forestDeep),
      SafetyStatus.waspada => (AppColors.cautionTint, AppColors.cautionInk),
      SafetyStatus.hindari => (AppColors.dangerTint, AppColors.dangerInk),
    };

    return Semantics(
      button: true,
      label: 'Buka hasil analisis ${product.name}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: AppRadius.allLg,
            border: isAvoid
                ? Border.all(color: AppColors.danger, width: 2)
                : Border.all(color: AppColors.hairline),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.sm,
                        vertical: AppSpace.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.canvas,
                        borderRadius: AppRadius.pill,
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Text(
                        product.mode.badgeLabel,
                        style: AppType.labelMd.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(product.name, style: AppType.titleMd),
                    if (isAvoid && result.peringatan.isNotEmpty) ...[
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        result.peringatan
                            .map((e) => e.bahan)
                            .take(2)
                            .join(' & '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.labelMd.copyWith(
                          color: AppColors.inkMuted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpace.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.md,
                        vertical: AppSpace.xs,
                      ),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: AppRadius.pill,
                        border: Border.all(color: AppColors.hairline),
                        boxShadow: AppShadows.chip,
                      ),
                      child: Text(
                        '${result.status.wireValue} • ${result.skor}%',
                        style: AppType.labelMd.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: pillFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.md),
              ClIconButton(
                icon: Icons.bookmark,
                semanticLabel: 'Hapus ${product.name} dari tersimpan',
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.isAvoid});

  final bool isAvoid;

  @override
  Widget build(BuildContext context) {
    return ClCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAvoid ? 'Belum ada produk hindari' : 'Belum ada produk aman',
            style: AppType.titleMd,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            isAvoid
                ? 'Produk berstatus HINDARI yang kamu simpan akan tampil di sini.'
                : 'Simpan hasil scan yang aman dari layar hasil analisis.',
            style: AppType.bodyMd.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
