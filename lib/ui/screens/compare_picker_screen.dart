import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../providers/appearance_provider.dart';
import '../../models/analysis_result.dart';
import '../../models/saved_product.dart';
import '../../models/scan_mode.dart';
import '../../providers/library_provider.dart';
import '../widgets/cl_widgets.dart';

/// T14 — Ganti produk pembanding (Pilihan 1 / Pilihan 2).
class ComparePickerScreen extends ConsumerStatefulWidget {
  const ComparePickerScreen({
    super.key,
    required this.mode,
    this.initialSlot = 0,
    this.onScanRequest,
  });

  final ScanMode mode;
  final int initialSlot;
  final VoidCallback? onScanRequest;

  @override
  ConsumerState<ComparePickerScreen> createState() =>
      _ComparePickerScreenState();
}

class _ComparePickerScreenState extends ConsumerState<ComparePickerScreen> {
  late int _slot = widget.initialSlot;
  final _search = TextEditingController();
  String _pickedId = '';

  @override
  void initState() {
    super.initState();
    final ids = ref.read(libraryProvider).compareIdsFor(widget.mode);
    if (_slot < ids.length && ids[_slot].isNotEmpty) {
      _pickedId = ids[_slot];
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _apply() {
    if (_pickedId.isEmpty) return;
    ref
        .read(libraryProvider.notifier)
        .setCompareSlot(widget.mode, _slot, _pickedId);
    Navigator.of(context).pop();
  }

  void _goScan() {
    Navigator.of(context).pop();
    widget.onScanRequest?.call();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(darkModeProvider);
    final library = ref.watch(libraryProvider);
    final ids = library.compareIdsFor(widget.mode);
    final currentId = _slot < ids.length ? ids[_slot] : '';
    SavedProduct? current;
    for (final product in library.products) {
      if (product.id == currentId) {
        current = product;
        break;
      }
    }

    final query = _search.text.trim().toLowerCase();
    final products = library
        .productsFor(widget.mode)
        .where((p) => query.isEmpty || p.name.toLowerCase().contains(query))
        .toList();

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
                            semanticLabel: 'Kembali ke perbandingan',
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          Expanded(
                            child: Text(
                              'Ganti Produk',
                              textAlign: TextAlign.center,
                              style: AppType.titleLg,
                            ),
                          ),
                          ClIconButton(
                            icon: Icons.qr_code_scanner,
                            semanticLabel: 'Scan produk baru',
                            onPressed: _goScan,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.lg),
                      ClSegmentedTabs(
                        labels: const ['Pilihan 1', 'Pilihan 2'],
                        index: _slot,
                        onChanged: (value) => setState(() => _slot = value),
                        semanticLabel: 'Pilih slot produk yang diganti',
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.lg,
                          vertical: AppSpace.md,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: AppRadius.allLg,
                          border: Border.all(color: AppColors.hairline),
                          boxShadow: AppShadows.card,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Mengganti Pilihan ${_slot + 1}',
                                    style: AppType.labelMd.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.inkMuted,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpace.xs),
                                  Text(
                                    current == null
                                        ? 'Belum dipilih'
                                        : '${current.name} '
                                              '(${current.result.skor}%)',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppType.titleMd,
                                  ),
                                ],
                              ),
                            ),
                            if (current != null) ...[
                              const SizedBox(width: AppSpace.md),
                              StatusPill(current.result.status),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      ClField(
                        icon: Icons.search,
                        child: TextField(
                          controller: _search,
                          onChanged: (_) => setState(() {}),
                          style: AppType.bodyMd.copyWith(fontSize: 16),
                          decoration: InputDecoration.collapsed(
                            hintText: 'Cari produk atau merek...',
                            hintStyle: AppType.bodyMd.copyWith(
                              fontSize: 16,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Dari Riwayat & Tersimpan',
                              style: AppType.titleMd,
                            ),
                          ),
                          ClPill('${products.length} produk'),
                        ],
                      ),
                      const SizedBox(height: AppSpace.md),
                      if (products.isEmpty)
                        ClCard(
                          padding: const EdgeInsets.all(AppSpace.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Belum ada produk ${widget.mode.shortLabel}',
                                style: AppType.titleMd,
                              ),
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                'Scan produk dulu supaya bisa dibandingkan.',
                                style: AppType.bodyMd.copyWith(
                                  color: AppColors.inkMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpace.md),
                              ClSecondaryButton(
                                label: 'Scan Produk',
                                icon: Icons.qr_code_scanner,
                                onPressed: _goScan,
                              ),
                            ],
                          ),
                        )
                      else
                        for (final product in products) ...[
                          _ProductOption(
                            product: product,
                            selected: product.id == _pickedId,
                            onTap: () => setState(() => _pickedId = product.id),
                          ),
                          const SizedBox(height: AppSpace.sm),
                        ],
                    ],
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(
                  AppSpace.pageMargin,
                  AppSpace.lg,
                  AppSpace.pageMargin,
                  AppSpace.lg + MediaQuery.paddingOf(context).bottom,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.hairline)),
                ),
                child: ClPrimaryButton(
                  label: 'Terapkan ke Pilihan ${_slot + 1}',
                  onPressed: _pickedId.isEmpty ? null : _apply,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductOption extends StatelessWidget {
  const _ProductOption({
    required this.product,
    required this.selected,
    required this.onTap,
  });

  final SavedProduct product;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final result = product.result;
    final (pillBg, pillFg) = switch (result.status) {
      SafetyStatus.aman => (AppColors.sageTint, AppColors.forestDeep),
      SafetyStatus.waspada => (AppColors.cautionTint, AppColors.cautionInk),
      SafetyStatus.hindari => (AppColors.dangerTint, AppColors.dangerInk),
    };

    return Semantics(
      button: true,
      selected: selected,
      label: product.name,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            color: selected ? AppColors.sageTint : AppColors.white,
            borderRadius: AppRadius.allLg,
            border: Border.all(color: AppColors.hairline),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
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
                        const SizedBox(width: AppSpace.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.sm,
                            vertical: AppSpace.xs,
                          ),
                          decoration: BoxDecoration(
                            color: pillBg,
                            borderRadius: AppRadius.pill,
                            border: Border.all(color: AppColors.hairline),
                          ),
                          child: Text(
                            '${result.status.wireValue} • ${result.skor}%',
                            style: AppType.labelMd.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: pillFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(product.name, style: AppType.titleMd),
                    if (result.peringatan.isNotEmpty) ...[
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        result.peringatan
                            .map((e) => e.bahan)
                            .take(2)
                            .join(' • '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.labelMd.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 20,
                color: selected ? AppColors.forestBright : AppColors.ink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
