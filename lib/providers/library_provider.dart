import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/analysis_result.dart';
import '../models/saved_product.dart';
import 'app_providers.dart';

class LibraryState {
  const LibraryState({
    this.products = const [],
    this.compareIds = const [],
  });

  final List<SavedProduct> products;
  final List<String> compareIds;

  List<SavedProduct> get safeProducts =>
      products.where((p) => p.category == BookmarkCategory.safe).toList();

  List<SavedProduct> get avoidProducts =>
      products.where((p) => p.category == BookmarkCategory.avoid).toList();

  List<SavedProduct> get compareSelection => products
      .where((p) => compareIds.contains(p.id))
      .take(2)
      .toList();

  LibraryState copyWith({
    List<SavedProduct>? products,
    List<String>? compareIds,
  }) {
    return LibraryState(
      products: products ?? this.products,
      compareIds: compareIds ?? this.compareIds,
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

  Future<void> removeProduct(String productId) async {
    final updated = state.products.where((p) => p.id != productId).toList();
    final updatedCompare =
        state.compareIds.where((id) => id != productId).toList();
    state = state.copyWith(products: updated, compareIds: updatedCompare);
    await ref.read(storageServiceProvider).saveProducts(updated);
  }

  void toggleCompare(String productId) {
    final current = List<String>.from(state.compareIds);
    if (current.contains(productId)) {
      current.remove(productId);
    } else {
      if (current.length >= 2) {
        current.removeAt(0);
      }
      current.add(productId);
    }
    state = state.copyWith(compareIds: current);
  }

  void clearCompare() {
    state = state.copyWith(compareIds: const []);
  }
}

final libraryProvider = NotifierProvider<LibraryNotifier, LibraryState>(
  LibraryNotifier.new,
);
