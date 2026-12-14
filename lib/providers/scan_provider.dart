import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../models/analysis_result.dart';
import '../models/saved_product.dart';
import '../models/scan_mode.dart';
import 'app_providers.dart';
import 'library_provider.dart';
import 'profile_provider.dart';

class FollowUpEntry {
  const FollowUpEntry({required this.question, required this.answer});

  final String question;
  final String answer;
}

class ScanState {
  const ScanState({
    this.activeMode = ScanMode.food,
    this.isLoading = false,
    this.isFollowUpLoading = false,
    this.result,
    this.errorMessage,
    this.selectedImage,
    this.followUps = const [],
    this.forceVision = false,
    this.savedProductId,
  });

  final ScanMode activeMode;
  final bool isLoading;
  final bool forceVision;
  final bool isFollowUpLoading;
  final AnalysisResult? result;
  final String? errorMessage;
  final File? selectedImage;
  final List<FollowUpEntry> followUps;
  final String? savedProductId;

  ScanState copyWith({
    ScanMode? activeMode,
    bool? isLoading,
    bool? isFollowUpLoading,
    bool? forceVision,
    AnalysisResult? result,
    bool clearResult = false,
    String? errorMessage,
    bool clearError = false,
    File? selectedImage,
    bool clearImage = false,
    List<FollowUpEntry>? followUps,
    String? savedProductId,
    bool clearSavedProduct = false,
  }) {
    return ScanState(
      activeMode: activeMode ?? this.activeMode,
      isLoading: isLoading ?? this.isLoading,
      isFollowUpLoading: isFollowUpLoading ?? this.isFollowUpLoading,
      forceVision: forceVision ?? this.forceVision,
      result: clearResult ? null : (result ?? this.result),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selectedImage: clearImage ? null : (selectedImage ?? this.selectedImage),
      followUps: followUps ?? this.followUps,
      savedProductId: clearSavedProduct
          ? null
          : (savedProductId ?? this.savedProductId),
    );
  }
}

class ScanNotifier extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanState();

  void setForceVision(bool value) {
    if (state.forceVision == value) return;
    state = state.copyWith(forceVision: value);
  }

  void setMode(ScanMode mode) {
    if (state.activeMode == mode) return;
    state = state.copyWith(activeMode: mode, clearError: true);
  }

  Future<void> pickAndAnalyze({
    required ImageSource source,
    bool cropImage = true,
    bool forceVision = false,
    String? productName,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final imageService = ref.read(imageServiceProvider);
      final picked = await imageService.pickImage(source);
      if (picked == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      File targetFile = picked;
      if (cropImage) {
        final cropped = await imageService.cropLabelArea(picked);
        if (cropped == null) {
          state = state.copyWith(isLoading: false);
          return;
        }
        targetFile = cropped;
      }

      await analyzeFile(
        imageFile: targetFile,
        forceVision: forceVision,
        productName: productName,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal memproses gambar: $e',
      );
    }
  }

  Future<void> analyzeFile({
    required File imageFile,
    bool forceVision = false,
    String? productName,
  }) async {
    state = state.copyWith(
      isLoading: true,
      selectedImage: imageFile,
      clearError: true,
      followUps: const [],
      clearSavedProduct: true,
    );

    try {
      final profile = ref.read(profileProvider);
      final pipeline = ref.read(scanPipelineServiceProvider);
      final result = await pipeline.analyzeImage(
        rawImageFile: imageFile,
        mode: state.activeMode,
        profile: profile,
        forceVision: forceVision,
      );

      // Nama dari AI dipakai dulu; pengguna tetap bisa mengganti namanya
      // di layar hasil analisis.
      final guessedName = result.productName?.trim() ?? '';
      final resolvedName = productName?.trim().isNotEmpty == true
          ? productName!.trim()
          : (guessedName.isNotEmpty
                ? guessedName
                : 'Produk ${state.activeMode.shortLabel}');

      final product = await ref
          .read(libraryProvider.notifier)
          .addHistory(
            name: resolvedName,
            result: result,
            imagePath: imageFile.path,
          );

      state = state.copyWith(
        isLoading: false,
        result: result,
        savedProductId: product.id,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> askFollowUp(String question) async {
    final currentResult = state.result;
    if (currentResult == null || question.trim().isEmpty) return;

    state = state.copyWith(isFollowUpLoading: true, clearError: true);
    try {
      final answer = await ref
          .read(aiRouterServiceProvider)
          .askFollowUp(
            mode: state.activeMode,
            profile: ref.read(profileProvider),
            previousResult: currentResult,
            question: question.trim(),
          );
      state = state.copyWith(
        isFollowUpLoading: false,
        followUps: [
          ...state.followUps,
          FollowUpEntry(question: question.trim(), answer: answer.trim()),
        ],
      );
    } catch (e) {
      state = state.copyWith(
        isFollowUpLoading: false,
        errorMessage: 'Gagal menjawab pertanyaan lanjutan: $e',
      );
    }
  }

  /// Tanya jawab tanpa konteks scan: pengguna mengetik nama produk sendiri.
  Future<void> askManual(String question) async {
    if (question.trim().isEmpty) return;

    state = state.copyWith(isFollowUpLoading: true, clearError: true);
    try {
      final answer = await ref
          .read(aiRouterServiceProvider)
          .askAboutProduct(
            mode: state.activeMode,
            profile: ref.read(profileProvider),
            question: question.trim(),
          );
      state = state.copyWith(
        isFollowUpLoading: false,
        followUps: [
          ...state.followUps,
          FollowUpEntry(question: question.trim(), answer: answer.trim()),
        ],
      );
    } catch (e) {
      state = state.copyWith(
        isFollowUpLoading: false,
        errorMessage: 'Gagal menjawab pertanyaan: $e',
      );
    }
  }

  /// Pakai produk dari riwayat sebagai konteks tanya jawab.
  void setContext(SavedProduct product) {
    state = state.copyWith(
      result: product.result,
      activeMode: product.mode,
      savedProductId: product.id,
      followUps: const [],
      clearError: true,
    );
  }

  void clearFollowUps() {
    state = state.copyWith(followUps: const [], clearError: true);
  }

  void reset() {
    state = ScanState(activeMode: state.activeMode);
  }
}

final scanProvider = NotifierProvider<ScanNotifier, ScanState>(
  ScanNotifier.new,
);
