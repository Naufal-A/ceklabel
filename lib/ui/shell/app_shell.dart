import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_tokens.dart';
import '../../providers/profile_provider.dart';
import '../screens/coming_soon_page.dart';
import '../screens/home_screen.dart';
import '../screens/profile_setup_screen.dart';
import '../widgets/cl_widgets.dart';

/// Shell navigasi utama: Scan, Bandingkan, Tersimpan.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const HomeScreen(),
      ComingSoonPage(
        title: 'Bandingkan Produk',
        description:
            'Bandingkan dua produk head-to-head. Tiket T13 dan T14 di '
            'docs/tickets/ui-tickets.md.',
        ticket: 'T13',
      ),
      ComingSoonPage(
        title: 'Tersimpan',
        description:
            'Daftar produk aman, produk yang harus dihindari, dan riwayat '
            'scan. Tiket T10 dan T11 di docs/tickets/ui-tickets.md.',
        ticket: 'T10',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: AppCanvas(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(index: _index, children: pages),
            ),
            AppBottomNav(
              index: _index,
              onChanged: (value) => setState(() => _index = value),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gerbang awal: onboarding dulu bila profil belum lengkap.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    return const _RootGateBody();
  }
}

class _RootGateBody extends ConsumerWidget {
  const _RootGateBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return profile.onboardingCompleted
        ? const AppShell()
        : const ProfileSetupScreen();
  }
}
