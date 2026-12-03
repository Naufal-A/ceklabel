import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/ai/ai_router_service.dart';
import '../services/image_service.dart';
import '../services/ocr_service.dart';
import '../services/scan_pipeline_service.dart';
import '../services/storage_service.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider harus di-override di ProviderScope pada main.dart',
  );
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(sharedPreferencesProvider));
});

final imageServiceProvider = Provider<ImageService>((ref) {
  return ImageService();
});

final ocrServiceProvider = Provider<OcrService>((ref) {
  final service = OcrService();
  ref.onDispose(service.dispose);
  return service;
});

final aiRouterServiceProvider = Provider<AiRouterService>((ref) {
  return AiRouterService();
});

final scanPipelineServiceProvider = Provider<ScanPipelineService>((ref) {
  return ScanPipelineService(
    imageService: ref.watch(imageServiceProvider),
    ocrService: ref.watch(ocrServiceProvider),
    storageService: ref.watch(storageServiceProvider),
    aiRouterService: ref.watch(aiRouterServiceProvider),
  );
});
