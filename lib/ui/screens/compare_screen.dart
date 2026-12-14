import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../models/analysis_result.dart';
import '../../models/saved_product.dart';
import '../../models/scan_mode.dart';
import '../../providers/library_provider.dart';
import '../widgets/cl_widgets.dart';
import 'coming_soon_page.dart';
import 'compare_picker_screen.dart';

/// T13 — Bandingkan produk head-to-head.
class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key, this.onScanRequest});

  /// Pindah ke tab Scan (dipakai tombol scan di layar pemilih).
  final VoidCallback? onScanRequest;

  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  ScanMode _mode = ScanMode.food;

  Future<void> _pick(int slot) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ComparePickerScreen(
          mode: _mode,
          initialSlot: slot,
          onScanRequest: widget.onScanRequest,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider);
    final selection = library.compareSelectionFor(_mode);
    final first = selection.isNotEmpty ? selection[0] : null;
    final second = selection.length > 1 ? selection[1] : null;
    final ready = first != null && second != null;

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
              Text('Bandingkan Produk', style: AppType.titleLg),
              const SizedBox(height: AppSpace.lg),
              ClSegmentedTabs(
                labels: const ['Makanan', 'Skincare', 'Obat Ringan'],
                index: _mode.index,
                onChanged: (value) =>
                    setState(() => _mode = ScanMode.values[value]),
                semanticLabel: 'Mode pemindaian',
              ),
              const SizedBox(height: AppSpace.lg),
              ClTabSwitcher(
                child: Column(
                  key: ValueKey('bandingkan-${_mode.key}'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _SlotCard(
                              slot: 0,
                              product: first,
                              onPick: () => _pick(0),
                            ),
                          ),
                          const SizedBox(width: AppSpace.md),
                          Expanded(
                            child: _SlotCard(
                              slot: 1,
                              product: second,
                              onPick: () => _pick(1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    if (!ready)
                      ClCard(
                        padding: const EdgeInsets.all(AppSpace.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pilih dua produk', style: AppType.titleMd),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              'Pilih produk dari riwayat atau daftar '
                              'tersimpan untuk membandingkan komposisinya.',
                              style: AppType.bodyMd.copyWith(
                                color: AppColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      _CompareTable(first: first, second: second),
                      const SizedBox(height: AppSpace.lg),
                      _ConclusionCard(first: first, second: second),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: AppSpace.pageMargin,
          bottom: AppSpace.md,
          child: ClAiFab(
            semanticLabel: 'Tanya AI tentang perbandingan',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  backgroundColor: AppColors.canvas,
                  body: AppCanvas(
                    child: ComingSoonPage(
                      title: 'Tanya AI Komposisi',
                      description:
                          'Tanya jawab tentang perbandingan produk. Tiket T09 '
                          'di docs/tickets/ui-tickets.md.',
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
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({
    required this.slot,
    required this.product,
    required this.onPick,
  });

  final int slot;
  final SavedProduct? product;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final isSafe = product?.result.status == SafetyStatus.aman;
    final (pillBg, pillFg) = switch (product?.result.status) {
      SafetyStatus.aman => (AppColors.white, AppColors.forest),
      SafetyStatus.waspada => (AppColors.cautionTint, AppColors.cautionInk),
      SafetyStatus.hindari => (AppColors.dangerTint, AppColors.dangerInk),
      null => (AppColors.canvas, AppColors.inkMuted),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: isSafe ? AppColors.sageTint : AppColors.white,
        borderRadius: AppRadius.allLg,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pilihan ${slot + 1}',
                      style: AppType.labelMd.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Ganti Pilihan ${slot + 1}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPick,
                      child: SizedBox(
                        height: 44,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.swap_horiz,
                              size: 14,
                              color: AppColors.forest,
                            ),
                            const SizedBox(width: AppSpace.xs),
                            Text(
                              product == null ? 'Pilih' : 'Ganti',
                              style: AppType.labelMd.copyWith(
                                fontSize: 12,
                                color: AppColors.forest,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                product?.name ?? 'Belum dipilih',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppType.titleMd,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product == null ? '—' : '${product!.result.skor}% Cocok',
                style: AppType.titleLg,
              ),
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
                  product?.result.status.wireValue ?? 'KOSONG',
                  style: AppType.monoSm.copyWith(color: pillFg),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _CellTone { safe, caution, danger, neutral }

class _CompareTable extends StatelessWidget {
  const _CompareTable({required this.first, required this.second});

  final SavedProduct first;
  final SavedProduct second;

  List<(String, (_CellTone, String), (_CellTone, String))> get _rows {
    final a = first.result;
    final b = second.result;
    return [
      ('Peringatan Bahan', _cellFor(a), _cellFor(b)),
      ('Skor Kecocokan', _scoreCell(a), _scoreCell(b)),
      (
        'Bahan Aman Terbaca',
        (
          a.bahanAman.isEmpty ? _CellTone.neutral : _CellTone.safe,
          '${a.bahanAman.length} bahan',
        ),
        (
          b.bahanAman.isEmpty ? _CellTone.neutral : _CellTone.safe,
          '${b.bahanAman.length} bahan',
        ),
      ),
    ];
  }

  static (_CellTone, String) _cellFor(AnalysisResult result) {
    if (result.peringatan.isEmpty) {
      return (_CellTone.safe, 'Bebas Pemicu');
    }
    final first = result.peringatan.first;
    final tone = switch (first.level) {
      SafetyStatus.hindari => _CellTone.danger,
      SafetyStatus.waspada => _CellTone.caution,
      SafetyStatus.aman => _CellTone.safe,
    };
    final extra = result.peringatan.length > 1
        ? ' +${result.peringatan.length - 1}'
        : '';
    return (tone, '${first.bahan}$extra');
  }

  static (_CellTone, String) _scoreCell(AnalysisResult result) {
    final tone = result.skor >= 80
        ? _CellTone.safe
        : result.skor >= 50
        ? _CellTone.caution
        : _CellTone.danger;
    return (tone, '${result.skor}%');
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.allLg,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.sm,
            ),
            decoration: const BoxDecoration(
              color: AppColors.acidLime,
              border: Border(bottom: BorderSide(color: AppColors.hairline)),
            ),
            child: Row(
              children: [
                Expanded(child: Text('Produk A', style: _headStyle)),
                Expanded(child: Text('Produk B', style: _headStyle)),
              ],
            ),
          ),
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                border: i == rows.length - 1
                    ? null
                    : const Border(
                        bottom: BorderSide(color: AppColors.hairline),
                      ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rows[i].$1, style: AppType.titleMd),
                  const SizedBox(height: AppSpace.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _CellChip(tone: rows[i].$2.$1, label: rows[i].$2.$2),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: _CellChip(tone: rows[i].$3.$1, label: rows[i].$3.$2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static final TextStyle _headStyle = AppType.labelMd.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );
}

class _CellChip extends StatelessWidget {
  const _CellChip({required this.tone, required this.label});

  final _CellTone tone;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (tone) {
      _CellTone.safe => (
        AppColors.sageTint,
        AppColors.forestDeep,
        Icons.check_circle,
      ),
      _CellTone.caution => (
        AppColors.cautionTint,
        AppColors.cautionInk,
        Icons.warning,
      ),
      _CellTone.danger => (
        AppColors.dangerTint,
        AppColors.dangerInk,
        Icons.error,
      ),
      _CellTone.neutral => (AppColors.canvas, AppColors.inkMuted, Icons.remove),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.allSm,
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: AppSpace.xs),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppType.labelMd.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConclusionCard extends StatelessWidget {
  const _ConclusionCard({required this.first, required this.second});

  final SavedProduct first;
  final SavedProduct second;

  @override
  Widget build(BuildContext context) {
    final better = second.result.skor >= first.result.skor ? second : first;
    final other = identical(better, first) ? second : first;
    final text = better.result.skor == other.result.skor
        ? 'Skor ${first.name} dan ${second.name} sama '
              '(${better.result.skor}%). ${better.result.ringkasan}'
        : '${better.name} lebih cocok untuk profilmu '
              '(${better.result.skor}% vs ${other.result.skor}%). '
              '${better.result.ringkasan}';

    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.allLg,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.acidLime,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.hairline),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 16,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Text('Kesimpulan AI', style: AppType.titleMd),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            text,
            style: AppType.bodyMd.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
