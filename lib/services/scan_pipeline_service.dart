import 'dart:io';

import '../core/utils/text_normalizer.dart';
import '../models/analysis_result.dart';
import '../models/scan_mode.dart';
import '../models/user_profile.dart';
import 'ai/ai_router_service.dart';
import 'image_service.dart';
import 'ocr_service.dart';
import 'storage_service.dart';

/// Mengorkestrasi pipeline Hybrid:
/// Kompresi -> Cache Check -> (Jalur 1: ML Kit OCR + Blacklist -> Text AI)
/// atau (Jalur 2: Vision AI untuk Tabel Gizi / OCR gagal terbaca).
class ScanPipelineService {
  ScanPipelineService({
    required this._imageService,
    required this._ocrService,
    required this._storageService,
    required this._aiRouterService,
  });

  final ImageService _imageService;
  final OcrService _ocrService;
  final StorageService _storageService;
  final AiRouterService _aiRouterService;

  Future<AnalysisResult> analyzeImage({
    required File rawImageFile,
    required ScanMode mode,
    required UserProfile profile,
    bool forceVision = false,
  }) async {
    final compressedFile = await _imageService.compressForAnalysis(
      rawImageFile,
    );
    final profileSignature = profile.signatureForMode(mode);

    // Jalur 2 langsung aktif jika user memilih "Cek Tabel Gizi" (forceVision)
    if (forceVision) {
      return _aiRouterService.analyzeVision(
        mode: mode,
        profile: profile,
        imageFile: compressedFile,
        isNutritionTable: mode == ScanMode.food,
      );
    }

    // Jalur 1: Ekstraksi OCR lokal (offline) + pre-filter blacklist
    final extraction = await _ocrService.extractAndFilter(
      imageFile: compressedFile,
      blacklistKeywords: profile.blacklistForMode(mode),
    );

    if (extraction.hasReadableText) {
      final cacheKey = TextNormalizer.buildCacheKey(
        modeKey: mode.key,
        normalizedText: extraction.normalizedText,
        profileSignature: profileSignature,
      );

      final cached = _storageService.getCachedAnalysis(cacheKey);
      if (cached != null) {
        return cached.copyWith(
          mode: mode,
          localBlacklistMatches: extraction.blacklistMatches,
        );
      }

      final result = await _aiRouterService.analyzeText(
        mode: mode,
        profile: profile,
        ocrText: extraction.normalizedText,
        localBlacklistMatches: extraction.blacklistMatches,
      );

      await _storageService.cacheAnalysis(cacheKey, result);
      return result;
    }

    // Fallback ke Jalur 2 (Vision AI) jika teks OCR gagal terbaca / kemasan melengkung
    return _aiRouterService.analyzeVision(
      mode: mode,
      profile: profile,
      imageFile: compressedFile,
      isNutritionTable: false,
    );
  }

  /// Jalur cepat untuk pengujian atau input teks komposisi langsung.
  Future<AnalysisResult> analyzeRawText({
    required String rawText,
    required ScanMode mode,
    required UserProfile profile,
  }) async {
    final normalized = TextNormalizer.cleanOcrText(rawText);
    final blacklistMatches = OcrService.findBlacklistMatches(
      normalized,
      profile.blacklistForMode(mode),
    );
    final cacheKey = TextNormalizer.buildCacheKey(
      modeKey: mode.key,
      normalizedText: normalized,
      profileSignature: profile.signatureForMode(mode),
    );

    final cached = _storageService.getCachedAnalysis(cacheKey);
    if (cached != null) {
      return cached.copyWith(
        mode: mode,
        localBlacklistMatches: blacklistMatches,
      );
    }

    final result = await _aiRouterService.analyzeText(
      mode: mode,
      profile: profile,
      ocrText: normalized,
      localBlacklistMatches: blacklistMatches,
    );

    await _storageService.cacheAnalysis(cacheKey, result);
    return result;
  }
}
