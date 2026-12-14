import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'scan_mode.dart';

class FoodProfile {
  const FoodProfile({
    this.allergies = const [],
    this.stomachSensitivities = const [],
    this.dietRestrictions = const [],
    this.customBlacklist = const [],
    this.note = '',
  });

  final List<String> allergies;
  final List<String> stomachSensitivities;
  final List<String> dietRestrictions;
  final List<String> customBlacklist;
  final String note;

  bool get isEmpty =>
      allergies.isEmpty &&
      stomachSensitivities.isEmpty &&
      dietRestrictions.isEmpty &&
      customBlacklist.isEmpty;

  List<String> get absoluteBlacklist => [...allergies, ...customBlacklist];

  FoodProfile copyWith({
    List<String>? allergies,
    List<String>? stomachSensitivities,
    List<String>? dietRestrictions,
    List<String>? customBlacklist,
    String? note,
  }) {
    return FoodProfile(
      allergies: allergies ?? this.allergies,
      stomachSensitivities: stomachSensitivities ?? this.stomachSensitivities,
      dietRestrictions: dietRestrictions ?? this.dietRestrictions,
      customBlacklist: customBlacklist ?? this.customBlacklist,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
    'allergies': allergies,
    'stomachSensitivities': stomachSensitivities,
    'dietRestrictions': dietRestrictions,
    'customBlacklist': customBlacklist,
    if (note.isNotEmpty) 'catatan': note,
  };

  factory FoodProfile.fromJson(Map<String, dynamic> json) {
    return FoodProfile(
      allergies: _stringList(json['allergies']),
      stomachSensitivities: _stringList(json['stomachSensitivities']),
      dietRestrictions: _stringList(json['dietRestrictions']),
      customBlacklist: _stringList(json['customBlacklist']),
      note: (json['catatan'] ?? '').toString(),
    );
  }
}

class SkincareProfile {
  const SkincareProfile({
    this.skinTypes = const [],
    this.avoidIngredients = const [],
    this.customBlacklist = const [],
    this.note = '',
  });

  final List<String> skinTypes;
  final List<String> avoidIngredients;
  final List<String> customBlacklist;
  final String note;

  bool get isEmpty =>
      skinTypes.isEmpty && avoidIngredients.isEmpty && customBlacklist.isEmpty;

  List<String> get absoluteBlacklist => [
    ...avoidIngredients,
    ...customBlacklist,
  ];

  SkincareProfile copyWith({
    List<String>? skinTypes,
    List<String>? avoidIngredients,
    List<String>? customBlacklist,
    String? note,
  }) {
    return SkincareProfile(
      skinTypes: skinTypes ?? this.skinTypes,
      avoidIngredients: avoidIngredients ?? this.avoidIngredients,
      customBlacklist: customBlacklist ?? this.customBlacklist,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
    'skinTypes': skinTypes,
    'avoidIngredients': avoidIngredients,
    'customBlacklist': customBlacklist,
    if (note.isNotEmpty) 'catatan': note,
  };

  factory SkincareProfile.fromJson(Map<String, dynamic> json) {
    return SkincareProfile(
      skinTypes: _stringList(json['skinTypes']),
      avoidIngredients: _stringList(json['avoidIngredients']),
      customBlacklist: _stringList(json['customBlacklist']),
      note: (json['catatan'] ?? '').toString(),
    );
  }
}

class MedicineProfile {
  const MedicineProfile({
    this.conditions = const [],
    this.activeIngredientAllergies = const [],
    this.specialNeeds = const [],
    this.customBlacklist = const [],
    this.note = '',
  });

  final List<String> conditions;
  final List<String> activeIngredientAllergies;
  final List<String> specialNeeds;
  final List<String> customBlacklist;
  final String note;

  bool get isEmpty =>
      conditions.isEmpty &&
      activeIngredientAllergies.isEmpty &&
      specialNeeds.isEmpty &&
      customBlacklist.isEmpty;

  List<String> get absoluteBlacklist => [
    ...activeIngredientAllergies,
    ...customBlacklist,
  ];

  MedicineProfile copyWith({
    List<String>? conditions,
    List<String>? activeIngredientAllergies,
    List<String>? specialNeeds,
    List<String>? customBlacklist,
    String? note,
  }) {
    return MedicineProfile(
      conditions: conditions ?? this.conditions,
      activeIngredientAllergies:
          activeIngredientAllergies ?? this.activeIngredientAllergies,
      specialNeeds: specialNeeds ?? this.specialNeeds,
      customBlacklist: customBlacklist ?? this.customBlacklist,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
    'conditions': conditions,
    'activeIngredientAllergies': activeIngredientAllergies,
    'specialNeeds': specialNeeds,
    'customBlacklist': customBlacklist,
    if (note.isNotEmpty) 'catatan': note,
  };

  factory MedicineProfile.fromJson(Map<String, dynamic> json) {
    return MedicineProfile(
      conditions: _stringList(json['conditions']),
      activeIngredientAllergies: _stringList(json['activeIngredientAllergies']),
      specialNeeds: _stringList(json['specialNeeds']),
      customBlacklist: _stringList(json['customBlacklist']),
      note: (json['catatan'] ?? '').toString(),
    );
  }
}

/// Profil pantangan pengguna yang disimpan lokal dan difilter per ScanMode.
class UserProfile {
  const UserProfile({
    this.food = const FoodProfile(),
    this.skincare = const SkincareProfile(),
    this.medicine = const MedicineProfile(),
    this.onboardingCompleted = false,
    this.nickname = '',
    this.aliasDetection = true,
    this.conflictAlert = true,
  });

  final FoodProfile food;
  final SkincareProfile skincare;
  final MedicineProfile medicine;
  final bool onboardingCompleted;
  final String nickname;

  /// Preferensi pemindaian: deteksi nama samaran bahan (whey = susu).
  final bool aliasDetection;

  /// Preferensi pemindaian: peringatkan bahan aktif yang bentrok.
  final bool conflictAlert;

  /// Semua pantangan aktif dari tiga domain, untuk ringkasan di profil.
  List<String> get allPantangan => [
    ...food.allergies,
    ...food.stomachSensitivities,
    ...food.dietRestrictions,
    ...skincare.avoidIngredients,
    ...skincare.skinTypes,
    ...medicine.activeIngredientAllergies,
    ...medicine.conditions,
  ];

  UserProfile copyWith({
    FoodProfile? food,
    SkincareProfile? skincare,
    MedicineProfile? medicine,
    bool? onboardingCompleted,
    String? nickname,
    bool? aliasDetection,
    bool? conflictAlert,
  }) {
    return UserProfile(
      food: food ?? this.food,
      skincare: skincare ?? this.skincare,
      medicine: medicine ?? this.medicine,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      nickname: nickname ?? this.nickname,
      aliasDetection: aliasDetection ?? this.aliasDetection,
      conflictAlert: conflictAlert ?? this.conflictAlert,
    );
  }

  /// Mengembalikan daftar kata kunci pantangan mutlak untuk pre-filter lokal 0-detik.
  List<String> blacklistForMode(ScanMode mode) {
    return switch (mode) {
      ScanMode.food => food.absoluteBlacklist,
      ScanMode.skincare => skincare.absoluteBlacklist,
      ScanMode.medicine => medicine.absoluteBlacklist,
    };
  }

  /// Mengembalikan potongan profil JSON yang relevan untuk mode aktif (hemat token).
  Map<String, dynamic> sliceForMode(ScanMode mode) {
    return switch (mode) {
      ScanMode.food => food.toJson(),
      ScanMode.skincare => skincare.toJson(),
      ScanMode.medicine => medicine.toJson(),
    };
  }

  /// Tanda tangan hash profil untuk memastikan cache lokal invalid saat profil berubah.
  String signatureForMode(ScanMode mode) {
    final payload = jsonEncode(sliceForMode(mode));
    return sha256.convert(utf8.encode(payload)).toString().substring(0, 12);
  }

  Map<String, dynamic> toJson() => {
    'food': food.toJson(),
    'skincare': skincare.toJson(),
    'medicine': medicine.toJson(),
    'onboardingCompleted': onboardingCompleted,
    if (nickname.isNotEmpty) 'nickname': nickname,
    'aliasDetection': aliasDetection,
    'conflictAlert': conflictAlert,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      food: json['food'] is Map<String, dynamic>
          ? FoodProfile.fromJson(json['food'] as Map<String, dynamic>)
          : const FoodProfile(),
      skincare: json['skincare'] is Map<String, dynamic>
          ? SkincareProfile.fromJson(json['skincare'] as Map<String, dynamic>)
          : const SkincareProfile(),
      medicine: json['medicine'] is Map<String, dynamic>
          ? MedicineProfile.fromJson(json['medicine'] as Map<String, dynamic>)
          : const MedicineProfile(),
      onboardingCompleted: json['onboardingCompleted'] == true,
      nickname: (json['nickname'] ?? '').toString(),
      aliasDetection: json['aliasDetection'] != false,
      conflictAlert: json['conflictAlert'] != false,
    );
  }
}

List<String> _stringList(dynamic value) {
  if (value is List) {
    return value
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return const [];
}
