import 'analysis_result.dart';
import 'scan_mode.dart';

enum BookmarkCategory {
  safe('safe', 'Daftar Produk Aman'),
  avoid('avoid', 'Daftar Hindari'),
  history('history', 'Riwayat Scan');

  const BookmarkCategory(this.key, this.label);
  final String key;
  final String label;

  static BookmarkCategory fromKey(String key) {
    return BookmarkCategory.values.firstWhere(
      (c) => c.key == key,
      orElse: () => BookmarkCategory.history,
    );
  }
}

/// Representasi produk yang tersimpan di riwayat atau daftar bookmark lokal.
class SavedProduct {
  const SavedProduct({
    required this.id,
    required this.name,
    required this.mode,
    required this.result,
    required this.savedAt,
    this.category = BookmarkCategory.history,
    this.imagePath,
  });

  final String id;
  final String name;
  final ScanMode mode;
  final AnalysisResult result;
  final DateTime savedAt;
  final BookmarkCategory category;
  final String? imagePath;

  SavedProduct copyWith({
    String? id,
    String? name,
    ScanMode? mode,
    AnalysisResult? result,
    DateTime? savedAt,
    BookmarkCategory? category,
    String? imagePath,
  }) {
    return SavedProduct(
      id: id ?? this.id,
      name: name ?? this.name,
      mode: mode ?? this.mode,
      result: result ?? this.result,
      savedAt: savedAt ?? this.savedAt,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mode': mode.key,
        'result': result.toJson(),
        'savedAt': savedAt.toIso8601String(),
        'category': category.key,
        if (imagePath != null) 'imagePath': imagePath,
      };

  factory SavedProduct.fromJson(Map<String, dynamic> json) {
    final mode = ScanMode.fromKey((json['mode'] ?? 'food').toString());
    return SavedProduct(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Produk Tanpa Nama').toString(),
      mode: mode,
      result: AnalysisResult.fromJson(
        Map<String, dynamic>.from(json['result'] as Map),
        mode: mode,
      ),
      savedAt: DateTime.tryParse((json['savedAt'] ?? '').toString()) ??
          DateTime.now(),
      category: BookmarkCategory.fromKey((json['category'] ?? '').toString()),
      imagePath: json['imagePath']?.toString(),
    );
  }
}
