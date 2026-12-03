import 'scan_mode.dart';

enum SafetyStatus {
  aman('AMAN'),
  waspada('WASPADA'),
  hindari('HINDARI');

  const SafetyStatus(this.wireValue);
  final String wireValue;

  static SafetyStatus fromString(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    return switch (normalized) {
      'AMAN' || 'SAFE' => SafetyStatus.aman,
      'HINDARI' || 'AVOID' || 'BAHAYA' => SafetyStatus.hindari,
      _ => SafetyStatus.waspada,
    };
  }
}

class IngredientWarning {
  const IngredientWarning({
    required this.bahan,
    required this.level,
    required this.alasan,
  });

  final String bahan;
  final SafetyStatus level;
  final String alasan;

  Map<String, dynamic> toJson() => {
        'bahan': bahan,
        'level': level.wireValue,
        'alasan': alasan,
      };

  factory IngredientWarning.fromJson(Map<String, dynamic> json) {
    return IngredientWarning(
      bahan: (json['bahan'] ?? 'Bahan tidak diketahui').toString().trim(),
      level: SafetyStatus.fromString(json['level']?.toString()),
      alasan: (json['alasan'] ?? '').toString().trim(),
    );
  }
}

/// Unified JSON Schema hasil analisis baik dari Jalur 1 (Text AI),
/// Jalur 2 (Vision AI), maupun Cache Lokal.
class AnalysisResult {
  const AnalysisResult({
    required this.status,
    required this.skor,
    required this.ringkasan,
    required this.peringatan,
    required this.bahanAman,
    this.mode = ScanMode.food,
    this.source = AnalysisSource.textAi,
    this.providerLabel,
    this.extractedText,
    this.localBlacklistMatches = const [],
  });

  final SafetyStatus status;
  final int skor;
  final String ringkasan;
  final List<IngredientWarning> peringatan;
  final List<String> bahanAman;
  final ScanMode mode;
  final AnalysisSource source;
  final String? providerLabel;
  final String? extractedText;
  final List<String> localBlacklistMatches;

  AnalysisResult copyWith({
    SafetyStatus? status,
    int? skor,
    String? ringkasan,
    List<IngredientWarning>? peringatan,
    List<String>? bahanAman,
    ScanMode? mode,
    AnalysisSource? source,
    String? providerLabel,
    String? extractedText,
    List<String>? localBlacklistMatches,
  }) {
    return AnalysisResult(
      status: status ?? this.status,
      skor: skor ?? this.skor,
      ringkasan: ringkasan ?? this.ringkasan,
      peringatan: peringatan ?? this.peringatan,
      bahanAman: bahanAman ?? this.bahanAman,
      mode: mode ?? this.mode,
      source: source ?? this.source,
      providerLabel: providerLabel ?? this.providerLabel,
      extractedText: extractedText ?? this.extractedText,
      localBlacklistMatches:
          localBlacklistMatches ?? this.localBlacklistMatches,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status.wireValue,
        'skor': skor,
        'ringkasan': ringkasan,
        'peringatan': peringatan.map((e) => e.toJson()).toList(),
        'bahan_aman': bahanAman,
        'mode': mode.key,
        'source': source.name,
        if (providerLabel != null) 'providerLabel': providerLabel,
        if (extractedText != null) 'extractedText': extractedText,
        if (localBlacklistMatches.isNotEmpty)
          'localBlacklistMatches': localBlacklistMatches,
      };

  factory AnalysisResult.fromJson(
    Map<String, dynamic> json, {
    ScanMode? mode,
    AnalysisSource source = AnalysisSource.textAi,
    String? providerLabel,
    String? extractedText,
    List<String> localBlacklistMatches = const [],
  }) {
    final rawScore = json['skor'];
    final parsedScore = switch (rawScore) {
      int v => v.clamp(0, 100),
      double v => v.round().clamp(0, 100),
      String s => (int.tryParse(s) ?? 50).clamp(0, 100),
      _ => 50,
    };

    final rawWarnings = json['peringatan'];
    final warnings = rawWarnings is List
        ? rawWarnings
            .whereType<Map>()
            .map((e) =>
                IngredientWarning.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <IngredientWarning>[];

    final rawSafe = json['bahan_aman'];
    final safeList = rawSafe is List
        ? rawSafe
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    final resolvedMode = mode ??
        (json['mode'] != null
            ? ScanMode.fromKey(json['mode'].toString())
            : ScanMode.food);

    return AnalysisResult(
      status: SafetyStatus.fromString(json['status']?.toString()),
      skor: parsedScore,
      ringkasan: (json['ringkasan'] ?? 'Hasil analisis tersedia.')
          .toString()
          .trim(),
      peringatan: warnings,
      bahanAman: safeList,
      mode: resolvedMode,
      source: source,
      providerLabel: providerLabel ?? json['providerLabel']?.toString(),
      extractedText: extractedText ?? json['extractedText']?.toString(),
      localBlacklistMatches: localBlacklistMatches.isNotEmpty
          ? localBlacklistMatches
          : (json['localBlacklistMatches'] is List
              ? (json['localBlacklistMatches'] as List)
                  .map((e) => e.toString())
                  .toList()
              : const []),
    );
  }
}

enum AnalysisSource {
  cache,
  textAi,
  visionAi,
}
