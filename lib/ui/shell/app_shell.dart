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
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _curve = Cubic(0.2, 0, 0, 1);

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      CompareScreen(onScanRequest: () => setState(() => _index = 0)),
      const SavedScreen(),
    ];
    final duration = clMotion(context, const Duration(milliseconds: 260));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: AppCanvas(
        child: Column(
          children: [
            Expanded(
              // Semua tab tetap hidup (state aman). Tab yang tidak aktif
              // memudar dan bergeser sedikit, mengikuti arah pindahnya.
              child: Stack(
                fit: StackFit.expand,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    _TabPage(
                      active: i == _index,
                      offset: i == _index
                          ? Offset.zero
                          : Offset(i < _index ? -0.04 : 0.04, 0),
                      duration: duration,
                      curve: _curve,
                      child: pages[i],
                    ),
                ],
              ),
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

/// Satu halaman tab: memudar dan bergeser pelan saat tidak aktif.
class _TabPage extends StatelessWidget {
  const _TabPage({
    required this.active,
    required this.offset,
    required this.duration,
    required this.curve,
    required this.child,
  });

  final bool active;
  final Offset offset;
  final Duration duration;
  final Curve curve;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !active,
      child: AnimatedOpacity(
        opacity: active ? 1 : 0,
        duration: duration,
        curve: curve,
        child: AnimatedSlide(
          offset: offset,
          duration: duration,
          curve: curve,
          child: child,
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
