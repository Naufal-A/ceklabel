import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../providers/appearance_provider.dart';
import '../widgets/cl_widgets.dart';

/// Halaman jujur "segera hadir" untuk rute yang tiketnya belum dikerjakan.
/// Dipakai agar tidak ada tombol atau navigasi yang mati.
class ComingSoonPage extends ConsumerWidget {
  const ComingSoonPage({
    super.key,
    required this.title,
    required this.description,
    this.ticket,
  });

  final String title;
  final String description;
  final String? ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(darkModeProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpace.pageMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: AppType.titleLg),
              const Spacer(),
              ClPill(
                ticket == null ? 'SEGERA HADIR' : 'SEGERA HADIR • $ticket',
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            description,
            style: AppType.bodyMd.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
