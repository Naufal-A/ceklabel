import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/env_config.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EnvConfig.load();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const CekLabelApp(),
    ),
  );
}

class CekLabelApp extends StatelessWidget {
  const CekLabelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CekLabel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      home: const _ArchitectureReadyPlaceholder(),
    );
  }
}

/// Placeholder sementara sebelum layar UI dari Google Stitch diimplementasikan.
class _ArchitectureReadyPlaceholder extends StatelessWidget {
  const _ArchitectureReadyPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('CekLabel Foundation Ready'),
      ),
    );
  }
}
