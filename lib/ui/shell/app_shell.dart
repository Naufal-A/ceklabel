import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_tokens.dart';
import '../../providers/profile_provider.dart';
import '../screens/compare_screen.dart';
import '../screens/home_screen.dart';
import '../screens/profile_setup_screen.dart';
import '../screens/saved_screen.dart';
import '../widgets/cl_widgets.dart';

/// Shell navigasi utama: Scan, Bandingkan, Tersimpan.
/// Pindah tab dengan geser kiri/kanan, seperti Instagram.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int value) {
    if (value == _index) return;
    setState(() => _index = value);
    if (!_controller.hasClients) return;
    _controller.animateToPage(
      value,
      duration: clMotion(context, const Duration(milliseconds: 320)),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: AppCanvas(
        child: Column(
          children: [
            Expanded(
              // Tiap tab tetap hidup, jadi posisi gulir dan isinya tidak
              // hilang saat digeser.
              child: ScrollConfiguration(
                // Geser dengan mouse juga harus jalan (web & desktop).
                behavior: _SwipeScrollBehavior(),
                child: PageView(
                  controller: _controller,
                  onPageChanged: (value) => setState(() => _index = value),
                  children: [
                    const _KeepAlivePage(child: HomeScreen()),
                    _KeepAlivePage(
                      child: CompareScreen(onScanRequest: () => _goTo(0)),
                    ),
                    const _KeepAlivePage(child: SavedScreen()),
                  ],
                ),
              ),
            ),
            AppBottomNav(index: _index, onChanged: _goTo),
          ],
        ),
      ),
    );
  }
}

/// Izinkan geser tab dengan mouse, bukan hanya sentuhan.
class _SwipeScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.unknown,
  };
}

/// Menjaga state satu tab selama berada di dalam [PageView].
class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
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
