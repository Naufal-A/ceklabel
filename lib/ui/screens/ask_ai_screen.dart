import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../models/analysis_result.dart';
import '../../models/scan_mode.dart';
import '../../models/user_profile.dart';
import '../../providers/library_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/scan_provider.dart';
import '../widgets/cl_widgets.dart';

/// T09 — Tanya AI Komposisi. Tanya jawab lanjutan tentang produk yang
/// sedang dipindai atau produk dari riwayat.
class AskAiScreen extends ConsumerStatefulWidget {
  const AskAiScreen({super.key, this.initialQuestion, this.manual = false});

  /// Pertanyaan yang langsung dikirim saat layar terbuka.
  final String? initialQuestion;

  /// Mode tanpa konteks scan: pengguna mengetik nama produk sendiri.
  final bool manual;

  @override
  ConsumerState<AskAiScreen> createState() => _AskAiScreenState();
}

class _AskAiScreenState extends ConsumerState<AskAiScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _historyOpen = false;

  @override
  void initState() {
    super.initState();
    final question = widget.initialQuestion?.trim() ?? '';
    if (question.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _send(question);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: clMotion(context, const Duration(milliseconds: 260)),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send(String question) async {
    final text = question.trim();
    final scan = ref.read(scanProvider);
    if (text.isEmpty || scan.isFollowUpLoading) return;
    if (scan.result == null && !widget.manual) return;
    _input.clear();
    final notifier = ref.read(scanProvider.notifier);
    if (scan.result != null) {
      await notifier.askFollowUp(text);
    } else {
      await notifier.askManual(text);
    }
    if (!mounted) return;
    _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    final scan = ref.watch(scanProvider);
    final library = ref.watch(libraryProvider);
    final profile = ref.watch(profileProvider);
    final result = scan.result;

    String productName = 'Produk ${scan.activeMode.shortLabel}';
    for (final product in library.products) {
      if (product.id == scan.savedProductId) {
        productName = product.name;
        break;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: AppCanvas(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.pageMargin,
                    AppSpace.lg,
                    AppSpace.pageMargin,
                    AppSpace.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(
                        modeLabel: 'Mode: ${scan.activeMode.badgeLabel}',
                        onBack: () => Navigator.of(context).maybePop(),
                        onReset: () {
                          ref.read(scanProvider.notifier).clearFollowUps();
                          setState(() => _historyOpen = false);
                        },
                      ),
                      const SizedBox(height: AppSpace.lg),
                      if (result == null && !widget.manual)
                        _NoContextCard(
                          onScan: () => Navigator.of(context).maybePop(),
                        )
                      else ...[
                        if (result == null)
                          const _ManualIntroCard()
                        else ...[
                          _ContextCard(
                            name: productName,
                            meta: _profileSummary(profile, scan.activeMode),
                            result: result,
                            open: _historyOpen,
                            onToggle: () =>
                                setState(() => _historyOpen = !_historyOpen),
                          ),
                          if (_historyOpen) ...[
                            const SizedBox(height: AppSpace.sm),
                            for (final product
                                in library.products.take(5)) ...[
                              _HistoryRow(
                                name: product.name,
                                score: product.result.skor,
                                status: product.result.status,
                                selected: product.id == scan.savedProductId,
                                onTap: () {
                                  ref
                                      .read(scanProvider.notifier)
                                      .setContext(product);
                                  setState(() => _historyOpen = false);
                                },
                              ),
                              const SizedBox(height: AppSpace.xs),
                            ],
                          ],
                          const SizedBox(height: AppSpace.lg),
                          _AiCard(
                            child: Text(
                              'Konteks: $productName (${result.skor}% Cocok). '
                              '${result.ringkasan} Tanyakan apa saja tentang '
                              'kandungan atau cara pakainya.',
                              style: AppType.bodyMd.copyWith(
                                color: AppColors.inkMuted,
                              ),
                            ),
                          ),
                        ],
                        for (final entry in scan.followUps) ...[
                          const SizedBox(height: AppSpace.lg),
                          _UserBubble(text: entry.question),
                          const SizedBox(height: AppSpace.lg),
                          _AiCard(
                            child: Text(
                              entry.answer,
                              style: AppType.bodyMd.copyWith(
                                color: AppColors.inkMuted,
                              ),
                            ),
                          ),
                        ],
                        if (scan.isFollowUpLoading) ...[
                          const SizedBox(height: AppSpace.lg),
                          const _ThinkingCard(),
                        ],
                        if (scan.errorMessage != null) ...[
                          const SizedBox(height: AppSpace.lg),
                          _AiCard(
                            child: Text(
                              scan.errorMessage!,
                              style: AppType.bodyMd.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              _Composer(
                questions: scan.activeMode.defaultFollowUps,
                controller: _input,
                enabled: (result != null || widget.manual) &&
                    !scan.isFollowUpLoading,
                hintText: widget.manual && result == null
                    ? 'Contoh: Cetaphil Gentle Skin Cleanser'
                    : null,
                onSend: _send,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _profileSummary(UserProfile profile, ScanMode mode) {
    final items = switch (mode) {
      ScanMode.food => [
        ...profile.food.allergies,
        ...profile.food.stomachSensitivities,
      ],
      ScanMode.skincare => [
        ...profile.skincare.skinTypes,
        ...profile.skincare.avoidIngredients,
      ],
      ScanMode.medicine => [
        ...profile.medicine.conditions,
        ...profile.medicine.activeIngredientAllergies,
      ],
    };
    if (items.isEmpty) return 'Profil: belum ada pantangan';
    return 'Profil: ${items.take(3).join(' • ')}';
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.modeLabel,
    required this.onBack,
    required this.onReset,
  });

  final String modeLabel;
  final VoidCallback onBack;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClIconButton(
          icon: Icons.arrow_back,
          semanticLabel: 'Kembali',
          onPressed: onBack,
        ),
        Expanded(
          child: Column(
            children: [
              Text('Tanya AI Komposisi', style: AppType.titleMd),
              const SizedBox(height: AppSpace.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.acidLime,
                  borderRadius: AppRadius.pill,
                  border: Border.all(color: AppColors.hairline),
                  boxShadow: AppShadows.chip,
                ),
                child: Text(modeLabel, style: AppType.monoSm),
              ),
            ],
          ),
        ),
        ClIconButton(
          icon: Icons.refresh,
          semanticLabel: 'Mulai obrolan baru',
          onPressed: onReset,
        ),
      ],
    );
  }
}

class _ContextCard extends StatelessWidget {
  const _ContextCard({
    required this.name,
    required this.meta,
    required this.result,
    required this.open,
    required this.onToggle,
  });

  final String name;
  final String meta;
  final AnalysisResult result;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (result.status) {
      SafetyStatus.aman => (AppColors.sageTint, AppColors.forestDeep),
      SafetyStatus.waspada => (AppColors.cautionTint, AppColors.cautionInk),
      SafetyStatus.hindari => (AppColors.dangerTint, AppColors.dangerInk),
    };
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.allLg,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.titleMd,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.labelMd.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.xs,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppRadius.pill,
                  border: Border.all(color: AppColors.hairline),
                  boxShadow: AppShadows.chip,
                ),
                child: Text(
                  '${result.skor}% Cocok',
                  style: AppType.labelMd.copyWith(
                    fontSize: 12,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          const Divider(height: AppSpace.sm, color: AppColors.hairline),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Sumber: Riwayat Scan',
                  style: AppType.labelMd.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
              Semantics(
                button: true,
                expanded: open,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggle,
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.history,
                          size: 16,
                          color: AppColors.ink,
                        ),
                        const SizedBox(width: AppSpace.xs),
                        Text('Pilih Riwayat', style: AppType.labelMd),
                        AnimatedRotation(
                          duration: clMotion(
                            context,
                            const Duration(milliseconds: 180),
                          ),
                          turns: open ? 0.5 : 0,
                          child: const Icon(
                            Icons.expand_more,
                            size: 16,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.name,
    required this.score,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int score;
  final SafetyStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      SafetyStatus.aman => AppColors.forest,
      SafetyStatus.waspada => AppColors.caution,
      SafetyStatus.hindari => AppColors.danger,
    };
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.acidLime : AppColors.white,
            borderRadius: AppRadius.allBase,
            border: Border.all(color: AppColors.hairline),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.labelMd,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Text(
                '$score%',
                style: AppType.labelMd.copyWith(
                  fontSize: 12,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.md,
          ),
          decoration: const BoxDecoration(
            color: AppColors.forest,
            borderRadius: BorderRadius.only(
              topLeft: AppRadius.lg,
              topRight: AppRadius.lg,
              bottomLeft: AppRadius.lg,
              bottomRight: AppRadius.sm,
            ),
            border: Border.fromBorderSide(BorderSide(color: AppColors.hairline)),
            boxShadow: AppShadows.card,
          ),
          child: Text(
            text,
            style: AppType.bodyMd.copyWith(color: AppColors.white),
          ),
        ),
      ),
    );
  }
}

class _AiCard extends StatelessWidget {
  const _AiCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.only(
          topLeft: AppRadius.base,
          topRight: AppRadius.lg,
          bottomLeft: AppRadius.sm,
          bottomRight: AppRadius.lg,
        ),
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.acidLime,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.hairline),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 14,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              Text('CekLabel AI', style: AppType.labelLg),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          child,
        ],
      ),
    );
  }
}

class _ThinkingCard extends StatelessWidget {
  const _ThinkingCard();

  @override
  Widget build(BuildContext context) {
    return _AiCard(
      child: Row(
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.forest,
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Text(
            'Membaca komposisi...',
            style: AppType.bodyMd.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _ManualIntroCard extends StatelessWidget {
  const _ManualIntroCard();

  @override
  Widget build(BuildContext context) {
    return ClCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ketik produknya', style: AppType.titleMd),
          const SizedBox(height: AppSpace.xs),
          Text(
            'Tulis nama produk atau tempel daftar komposisinya. AI menjawab '
            'dari pengetahuan umum dan profilmu, jadi tetap cek kemasan ya.',
            style: AppType.bodyMd.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _NoContextCard extends StatelessWidget {
  const _NoContextCard({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return ClCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Belum ada produk', style: AppType.titleMd),
          const SizedBox(height: AppSpace.xs),
          Text(
            'Scan label dulu, atau pilih produk dari riwayat, supaya AI bisa '
            'menjawab soal komposisinya.',
            style: AppType.bodyMd.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),
          ClSecondaryButton(
            label: 'Kembali',
            icon: Icons.arrow_back,
            onPressed: onScan,
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.questions,
    required this.controller,
    required this.enabled,
    required this.onSend,
    this.hintText,
  });

  final List<String> questions;
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onSend;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpace.pageMargin,
        AppSpace.md,
        AppSpace.pageMargin,
        AppSpace.lg + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: questions.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.sm),
              itemBuilder: (context, index) {
                final question = questions[index];
                return Semantics(
                  button: true,
                  label: question,
                  child: GestureDetector(
                    onTap: enabled ? () => onSend(question) : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.lg,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: AppRadius.pill,
                        border: Border.all(color: AppColors.hairline),
                        boxShadow: AppShadows.chip,
                      ),
                      child: Center(
                        child: Text(question, style: AppType.labelMd),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.xs,
              AppSpace.xs,
              AppSpace.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: AppRadius.pill,
              border: Border.all(color: AppColors.hairline),
              boxShadow: AppShadows.chip,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    enabled: enabled,
                    textInputAction: TextInputAction.send,
                    onSubmitted: onSend,
                    style: AppType.bodyMd.copyWith(fontSize: 16),
                    decoration: InputDecoration.collapsed(
                      hintText: !enabled
                          ? 'Scan produk dulu untuk bertanya'
                          : (hintText ?? 'Tanya seputar komposisi...'),
                      hintStyle: AppType.bodyMd.copyWith(
                        fontSize: 16,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'Kirim pertanyaan',
                  child: GestureDetector(
                    onTap: enabled ? () => onSend(controller.text) : null,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: enabled
                            ? AppColors.forest
                            : AppColors.hairlineSoft,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: const Icon(
                        Icons.send,
                        size: 18,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
