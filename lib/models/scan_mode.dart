/// Tiga konteks domain pemindaian yang dipisahkan agar penilaian AI presisi.
enum ScanMode {
  food(
    key: 'food',
    label: 'Makanan & Minuman',
    shortLabel: 'Makanan',
    defaultFollowUps: [
      'Apakah gulanya tergolong tinggi?',
      'Aman dikonsumsi penderita maag/GERD?',
      'Ada alergen tersembunyi di komposisi?',
    ],
  ),
  skincare(
    key: 'skincare',
    label: 'Skincare',
    shortLabel: 'Skincare',
    defaultFollowUps: [
      'Boleh dipakai pagi hari?',
      'Aman digabung dengan Retinol atau AHA/BHA?',
      'Berpotensi menyumbat pori (komedogenik)?',
    ],
  ),
  medicine(
    key: 'medicine',
    label: 'Obat Ringan',
    shortLabel: 'Obat',
    defaultFollowUps: [
      'Boleh diminum sebelum makan?',
      'Apakah menyebabkan kantuk saat berkendara?',
      'Apa risiko duplikasi zat aktif yang perlu diwaspadai?',
    ],
  );

  const ScanMode({
    required this.key,
    required this.label,
    required this.shortLabel,
    required this.defaultFollowUps,
  });

  final String key;
  final String label;
  final String shortLabel;
  final List<String> defaultFollowUps;

  /// Label pendek untuk pill badge ("Obat Ringan", bukan "Obat").
  String get badgeLabel =>
      this == ScanMode.medicine ? 'Obat Ringan' : shortLabel;

  static ScanMode fromKey(String key) {
    return ScanMode.values.firstWhere(
      (mode) => mode.key == key,
      orElse: () => ScanMode.food,
    );
  }
}
