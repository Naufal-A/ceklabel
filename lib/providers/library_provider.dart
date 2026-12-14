import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/analysis_result.dart';
import '../models/saved_product.dart';
import '../models/scan_mode.dart';
import 'app_providers.dart';

class LibraryState {
  const LibraryState({this.products = const [], this.compareByMode = const {}});

  final List<SavedProduct> products;

  /// Dua id produk yang dipilih untuk dibandingkan, dipisah per mode scan.
  final Map<String, List<String>> compareByMode;

  List<SavedProduct> get safeProducts =>
      products.where((p) => p.category == BookmarkCategory.safe).toList();

  List<SavedProduct> get avoidProducts =>
      products.where((p) => p.category == BookmarkCategory.avoid).toList();

  List<String> compareIdsFor(ScanMode mode) =>
      compareByMode[mode.key] ?? const [];

  List<SavedProduct> compareSelectionFor(ScanMode mode) {
    final ids = compareIdsFor(mode);
    return products.where((p) => ids.contains(p.id)).take(2).toList();
  }

  List<SavedProduct> productsFor(ScanMode mode) =>
      products.where((p) => p.mode == mode).toList();

  LibraryState copyWith({
    List<SavedProduct>? products,
    Map<String, List<String>>? compareByMode,
  }) {
    return LibraryState(
      products: products ?? this.products,
      compareByMode: compareByMode ?? this.compareByMode,
    );
  }
}

class LibraryNotifier extends Notifier<LibraryState> {
  @override
  LibraryState build() {
    final saved = ref.read(storageServiceProvider).loadSavedProducts();
    return LibraryState(products: saved);
  }

  Future<SavedProduct> addHistory({
    required String name,
    required AnalysisResult result,
    String? imagePath,
  }) async {
    final item = SavedProduct(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      mode: result.mode,
      result: result,
      savedAt: DateTime.now(),
      category: BookmarkCategory.history,
      imagePath: imagePath,
    );
    final updated = [item, ...state.products];
    state = state.copyWith(products: updated);
    await ref.read(storageServiceProvider).saveProducts(updated);
    return item;
  }

  Future<void> setBookmarkCategory(
    String productId,
    BookmarkCategory category,
  ) async {
    final updated = state.products
        .map((p) => p.id == productId ? p.copyWith(category: category) : p)
        .toList();
    state = state.copyWith(products: updated);
    await ref.read(storageServiceProvider).saveProducts(updated);
  }

  /// Ganti nama produk yang sudah tersimpan (nama tebakan AI bisa salah).
  Future<void> renameProduct(String productId, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final updated = state.products
        .map((p) => p.id == productId ? p.copyWith(name: trimmed) : p)
        .toList();
    state = state.copyWith(products: updated);
    await ref.read(storageServiceProvider).saveProducts(updated);
  }

  Future<void> removeProduct(String productId) async {
    final updated = state.products.where((p) => p.id != productId).toList();
    final updatedCompare = {
      for (final entry in state.compareByMode.entries)
        entry.key: entry.value.where((id) => id != productId).toList(),
    };
    state = state.copyWith(products: updated, compareByMode: updatedCompare);
    await ref.read(storageServiceProvider).saveProducts(updated);
  }

  /// Isi satu slot perbandingan (0 atau 1) untuk mode tertentu.
  void setCompareSlot(ScanMode mode, int slot, String productId) {
    final current = List<String>.from(state.compareIdsFor(mode));
    while (current.length < 2) {
      current.add('');
    }
    current[slot] = productId;
    state = state.copyWith(
      compareByMode: {...state.compareByMode, mode.key: current},
    );
  }

  void toggleCompare(ScanMode mode, String productId) {
    final current = List<String>.from(state.compareIdsFor(mode));
    if (current.contains(productId)) {
      current.remove(productId);
    } else {
      if (current.length >= 2) {
        current.removeAt(0);
      }
      current.add(productId);
    }
    state = state.copyWith(
      compareByMode: {...state.compareByMode, mode.key: current},
    );
  }

  void clearCompare(ScanMode mode) {
    state = state.copyWith(
      compareByMode: {...state.compareByMode, mode.key: const []},
    );
  }
}

final libraryProvider = NotifierProvider<LibraryNotifier, LibraryState>(
  LibraryNotifier.new,
);
