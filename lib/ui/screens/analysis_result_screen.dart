import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../models/analysis_result.dart';
import '../../models/saved_product.dart';
import '../../providers/library_provider.dart';
import '../widgets/cl_widgets.dart';
import 'ask_ai_screen.dart';
import 'coming_soon_page.dart';

/// Layar hasil analisis (T06 AMAN, T07 BAHAYA, T08 umum).
/// Satu layar, tema mengikuti status hasil.
class AnalysisResultScreen extends ConsumerStatefulWidget {
  const AnalysisResultScreen({
    super.key,
    required this.result,
    this.savedProductId,
  });

  final AnalysisResult result;
  final String? savedProductId;

  @override
  ConsumerState<AnalysisResultScreen> createState() =>
      _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends ConsumerState<AnalysisResultScreen> {
  bool _saved = false;

  bool get _isAvoid => widget.result.status == SafetyStatus.hindari;

  BookmarkCategory get _targetCategory =>
      _isAvoid ? BookmarkCategory.avoid : BookmarkCategory.safe;

  Future<void> _save() async {
    final id = widget.savedProductId;
    if (id == null) {
      _toast('Hasil ini belum bisa disimpan. Coba scan ulang.');
      return;
    }
    await ref
        .read(libraryProvider.notifier)
        .setBookmarkCategory(id, _targetCategory);
    if (!mounted) return;
    setState(() => _saved = true);
    _toast(_isAvoid ? 'Disimpan ke Daftar Hindari' : 'Disimpan ke Daftar Aman');
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.ink),
    );
  }

  void _openComingSoon(String title, String description, String ticket) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: AppColors.canvas,
          body: AppCanvas(
            child: ComingSoonPage(
              title: title,
              description: description,
              ticket: ticket,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final theme = _StatusTheme.of(result.status);
    final warnings = result.peringatan;
    final highlightSafe = result.status == SafetyStatus.aman
        ? result.bahanAman.take(2).toList()
        : const <String>[];
    final restSafe = [...result.bahanAman.skip(highlightSafe.length)];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: AppCanvas(
        child: SafeArea(
          bottom: false,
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
                      _TopBar(
                        modeLabel: 'Mode: ${result.mode.shortLabel}',
                        saved: _saved,
                        onBack: () => Navigator.of(context).maybePop(),
                        onSave: _save,
                      ),
                      const SizedBox(height: AppSpace.lg),
                      _SummaryCard(result: result, theme: theme),
                      const SizedBox(height: AppSpace.lg),
                      if (highlightSafe.isNotEmpty) ...[
                        Text(
                          'Sorotan Bahan Utama (${highlightSafe.length})',
                          style: AppType.titleMd,
                        ),
                        const SizedBox(height: AppSpace.md),
                        for (final bahan in highlightSafe) ...[
                          _SafeHighlightCard(bahan: bahan),
                          const SizedBox(height: AppSpace.sm),
                        ],
                        if (restSafe.isNotEmpty)
                          _SafeAccordion(ingredients: restSafe),
                        const SizedBox(height: AppSpace.lg),
                      ],
                      if (warnings.isNotEmpty) ...[
                        Text(
                          '${theme.sectionTitle} (${warnings.length})',
                          style: AppType.titleMd,
                        ),
                        const SizedBox(height: AppSpace.md),
                        for (final warning in warnings) ...[
                          _WarningCard(warning: warning),
                          const SizedBox(height: AppSpace.sm),
                        ],
                        if (restSafe.isNotEmpty)
                          _SafeAccordion(ingredients: restSafe),
                        const SizedBox(height: AppSpace.lg),
                      ],
                      if (warnings.isEmpty &&
                          highlightSafe.isEmpty &&
                          restSafe.isNotEmpty) ...[
                        Text('Bahan Terbaca', style: AppType.titleMd),
                        const SizedBox(height: AppSpace.md),
                        _SafeAccordion(ingredients: restSafe, startOpen: true),
                        const SizedBox(height: AppSpace.lg),
                      ],
                      _FollowUpChips(
                        questions: result.mode.defaultFollowUps,
                        onTap: (question) => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                AskAiScreen(initialQuestion: question),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _FooterBar(
                saved: _saved,
                actionLabel: _isAvoid ? 'Simpan Jangan Beli' : 'Simpan ke Daftar',
                onCompare: () => _openComingSoon(
                  'Bandingkan Produk',
                  'Perbandingan head-to-head dua produk. Tiket T13 di '
                      'docs/tickets/ui-tickets.md.',
                  'T13',
                ),
                onSave: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Palet dan salinan yang berubah mengikuti status hasil.
class _StatusTheme {
  const _StatusTheme({
    required this.surface,
    required this.pillBg,
    required this.pillFg,
    required this.ink,
    required this.border,
    required this.icon,
    required this.sectionTitle,
  });

  final Color surface;
  final Color pillBg;
  final Color pillFg;
  final Color ink;
  final Color border;
  final IconData icon;
  final String sectionTitle;

  static _StatusTheme of(SafetyStatus status) {
    return switch (status) {
      SafetyStatus.aman => const _StatusTheme(
        surface: AppColors.sageTint,
        pillBg: AppColors.forest,
        pillFg: AppColors.white,
        ink: AppColors.forestDeep,
        border: AppColors.sageBorder,
        icon: Icons.check_circle,
        sectionTitle: 'Sorotan Bahan Utama',
      ),
      SafetyStatus.waspada => const _StatusTheme(
        surface: AppColors.cautionTint,
        pillBg: AppColors.caution,
        pillFg: AppColors.white,
        ink: AppColors.cautionInk,
        border: AppColors.caution,
        icon: Icons.warning,
        sectionTitle: 'Bahan Perlu Diperhatikan',
      ),
      SafetyStatus.hindari => const _StatusTheme(
        surface: AppColors.dangerTint,
        pillBg: AppColors.danger,
        pillFg: AppColors.white,
        ink: AppColors.dangerInk,
        border: AppColors.danger,
        icon: Icons.error,
        sectionTitle: 'Bahan Berbahaya',
      ),
    };
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.modeLabel,
    required this.saved,
    required this.onBack,
    required this.onSave,
  });

  final String modeLabel;
  final bool saved;
  final VoidCallback onBack;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClIconButton(
          icon: Icons.arrow_back,
          semanticLabel: 'Kembali',
          onPressed: onBack,
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.acidLime,
            borderRadius: AppRadius.pill,
            border: Border.all(color: AppColors.hairline),
            boxShadow: AppShadows.chip,
          ),
          child: Text(modeLabel, style: AppType.monoSm),
        ),
        const Spacer(),
        ClIconButton(
          icon: saved ? Icons.bookmark : Icons.bookmark_border,
          semanticLabel: 'Simpan hasil',
          active: saved,
          onPressed: onSave,
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.result, required this.theme});

  final AnalysisResult result;
  final _StatusTheme theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: AppRadius.allLg,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: theme.pillBg,
                  borderRadius: AppRadius.pill,
                  border: Border.all(color: AppColors.hairline),
                  boxShadow: AppShadows.chip,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(theme.icon, size: 14, color: theme.pillFg),
                    const SizedBox(width: 4),
                    Text(
                      result.status.wireValue,
                      style: AppType.monoSm.copyWith(color: theme.pillFg),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '${result.skor}% Cocok',
                style: AppType.titleLg.copyWith(color: theme.ink),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            result.ringkasan,
            style: AppType.titleMd.copyWith(color: theme.ink),
          ),
        ],
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.warning});

  final IngredientWarning warning;

  @override
  Widget build(BuildContext context) {
    final (border, bg, fg) = switch (warning.level) {
      SafetyStatus.hindari => (
        AppColors.danger,
        AppColors.dangerTint,
        AppColors.dangerInk,
      ),
      SafetyStatus.waspada => (
        AppColors.caution,
        AppColors.cautionTint,
        AppColors.cautionInk,
      ),
      SafetyStatus.aman => (
        AppColors.sageBorder,
        AppColors.sageTint,
        AppColors.forestDeep,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.allLg,
        border: Border.all(color: border, width: 2),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(warning.bahan, style: AppType.titleMd)),
              const SizedBox(width: AppSpace.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppRadius.pill,
                  border: Border.all(color: AppColors.hairline),
                  boxShadow: AppShadows.chip,
                ),
                child: Text(
                  warning.level.wireValue,
                  style: AppType.monoSm.copyWith(color: fg),
                ),
              ),
            ],
          ),
          if (warning.alasan.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              warning.alasan,
              style: AppType.bodyMd.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _SafeHighlightCard extends StatelessWidget {
  const _SafeHighlightCard({required this.bahan});

  final String bahan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.allLg,
        border: Border.all(color: AppColors.sageBorder, width: 2),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Expanded(child: Text(bahan, style: AppType.titleMd)),
          const SizedBox(width: AppSpace.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.sageTint,
              borderRadius: AppRadius.pill,
              border: Border.all(color: AppColors.hairline),
              boxShadow: AppShadows.chip,
            ),
            child: Text(
              SafetyStatus.aman.wireValue,
              style: AppType.monoSm.copyWith(color: AppColors.forestDeep),
            ),
          ),
        ],
      ),
    );
  }
}

/// Akordeon \"N Bahan Lainnya Aman\".
class _SafeAccordion extends StatefulWidget {
  const _SafeAccordion({required this.ingredients, this.startOpen = false});

  final List<String> ingredients;
  final bool startOpen;

  @override
  State<_SafeAccordion> createState() => _SafeAccordionState();
}

class _SafeAccordionState extends State<_SafeAccordion> {
  late bool _open = widget.startOpen;

  @override
  Widget build(BuildContext context) {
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
          Semantics(
            button: true,
            expanded: _open,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _open = !_open),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: AppColors.forest,
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        '${widget.ingredients.length} Bahan Lainnya Aman',
                        style: AppType.titleMd,
                      ),
                    ),
                    AnimatedRotation(
                      duration: const Duration(milliseconds: 100),
                      turns: _open ? 0.5 : 0,
                      child: const Icon(
                        Icons.expand_more,
                        size: 20,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_open)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.sm,
                AppSpace.lg,
                AppSpace.lg,
              ),
              decoration: const BoxDecoration(
                color: AppColors.canvas,
                border: Border(top: BorderSide(color: AppColors.hairline)),
              ),
              child: Text(
                widget.ingredients.join(', '),
                style: AppType.bodyMd.copyWith(color: AppColors.inkMuted),
              ),
            ),
        ],
      ),
    );
  }
}

class _FollowUpChips extends StatelessWidget {
  const _FollowUpChips({required this.questions, required this.onTap});

  final List<String> questions;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final question in questions) ...[
            GestureDetector(
              onTap: () => onTap(question),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.lg,
                  vertical: AppSpace.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: AppRadius.pill,
                  border: Border.all(color: AppColors.hairline),
                  boxShadow: AppShadows.chip,
                ),
                child: Center(child: Text(question, style: AppType.labelMd)),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
          ],
        ],
      ),
    );
  }
}

class _FooterBar extends StatelessWidget {
  const _FooterBar({
    required this.saved,
    required this.actionLabel,
    required this.onCompare,
    required this.onSave,
  });

  final bool saved;
  final String actionLabel;
  final VoidCallback onCompare;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpace.pageMargin,
        AppSpace.lg,
        AppSpace.pageMargin,
        AppSpace.lg + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: ClSecondaryButton(
              label: 'Bandingkan Produk',
              onPressed: onCompare,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: ClPrimaryButton(
              label: saved ? 'Tersimpan' : actionLabel,
              onPressed: onSave,
            ),
          ),
        ],
      ),
    );
  }
}
