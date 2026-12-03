import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/scan_mode.dart';
import '../providers/profile_provider.dart';

/// Halaman onboarding cepat untuk mengatur profil pantangan pengguna
/// berdasarkan kategori Makanan, Skincare, dan Obat.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({
    super.key,
    this.onCompleted,
  });

  /// Callback opsional setelah pengguna menyimpan atau melewati onboarding.
  final VoidCallback? onCompleted;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  // Design tokens dari Google Stitch (Fast Onboarding Profile Setup).
  static const Color _offWhite = Color(0xFFF8FAFC);
  static const Color _darkSlate = Color(0xFF0F172A);
  static const Color _safeEmerald = Color(0xFF059669);
  static const Color _safeTint = Color(0xFFECFDF5);
  static const Color _safeBorder = Color(0xFF34D399);
  static const Color _lightSecondary = Color(0xFF006C4A);
  static const Color _onSurface = Color(0xFF0B1C30);
  static const Color _onSurfaceVariant = Color(0xFF45464D);
  static const Color _outline = Color(0xFF76777D);
  static const Color _outlineVariant = Color(0xFFC6C6CD);
  static const Color _surfaceVariant = Color(0xFFE2E2E9);
  static const Color _surfaceLowest = Color(0xFFFFFFFF);

  static const List<BoxShadow> _cardShadow = [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x080F172A),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<String> _foodAllergyOptions = [
    'Kacang',
    'Susu / Laktosa',
    'Seafood',
    'Gluten',
    'Pemanis Buatan',
    'Tinggi Gula',
  ];

  static const List<String> _foodDigestiveOptions = [
    'Asam Lambung / GERD',
    'Maag Akut',
    'Sensitif Kafein',
    'Hipertensi',
  ];

  static const List<String> _skincareAvoidOptions = [
    'Alkohol Denat',
    'Paraben',
    'Fragrance / Parfum',
    'SLS / SLES',
    'Retinol',
  ];

  static const List<String> _skincareConditionOptions = [
    'Kulit Sensitif',
    'Rentan Jerawat',
    'Ibu Hamil',
  ];

  static const List<String> _medicineAllergyOptions = [
    'Penisilin',
    'Aspirin / NSAID',
    'Sulfa',
  ];

  static const List<String> _medicineConditionOptions = [
    'Gangguan Ginjal',
    'Ibu Menyusui',
    'Diabetes',
  ];

  final TextEditingController _nicknameController = TextEditingController();
  final FocusNode _nicknameFocusNode = FocusNode();

  ScanMode _selectedMode = ScanMode.food;
  bool _isSaving = false;
  bool _isNicknameFocused = false;

  late Set<String> _selectedFoodAllergies;
  late Set<String> _selectedFoodDigestive;
  late Set<String> _selectedSkincareAvoid;
  late Set<String> _selectedSkincareConditions;
  late Set<String> _selectedMedicineAllergies;
  late Set<String> _selectedMedicineConditions;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    _selectedFoodAllergies = Set<String>.from(profile.food.allergies);
    _selectedFoodDigestive = Set<String>.from(profile.food.stomachSensitivities);
    _selectedSkincareAvoid = Set<String>.from(profile.skincare.avoidIngredients);
    _selectedSkincareConditions = Set<String>.from(profile.skincare.skinTypes);
    _selectedMedicineAllergies =
        Set<String>.from(profile.medicine.activeIngredientAllergies);
    _selectedMedicineConditions = Set<String>.from(profile.medicine.conditions);

    _nicknameFocusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (_isNicknameFocused != _nicknameFocusNode.hasFocus) {
      setState(() {
        _isNicknameFocused = _nicknameFocusNode.hasFocus;
      });
    }
  }

  @override
  void dispose() {
    _nicknameFocusNode.removeListener(_handleFocusChange);
    _nicknameFocusNode.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  void _toggleOption(Set<String> target, String value) {
    setState(() {
      if (target.contains(value)) {
        target.remove(value);
      } else {
        target.add(value);
      }
    });
  }

  Future<void> _handleSaveAndContinue() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final current = ref.read(profileProvider);
      final notifier = ref.read(profileProvider.notifier);

      await notifier.updateFoodProfile(
        current.food.copyWith(
          allergies: _selectedFoodAllergies.toList(),
          stomachSensitivities: _selectedFoodDigestive.toList(),
        ),
      );
      await notifier.updateSkincareProfile(
        current.skincare.copyWith(
          avoidIngredients: _selectedSkincareAvoid.toList(),
          skinTypes: _selectedSkincareConditions.toList(),
        ),
      );
      await notifier.updateMedicineProfile(
        current.medicine.copyWith(
          activeIngredientAllergies: _selectedMedicineAllergies.toList(),
          conditions: _selectedMedicineConditions.toList(),
        ),
      );
      await notifier.completeOnboarding();

      if (!mounted) return;
      _finishFlow(saved: true);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleSkip() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      await ref.read(profileProvider.notifier).completeOnboarding();
      if (!mounted) return;
      _finishFlow(saved: false);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _finishFlow({required bool saved}) {
    if (widget.onCompleted != null) {
      widget.onCompleted!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Profil pantangan berhasil disimpan.'
              : 'Onboarding dilewati. Kamu bisa mengaturnya nanti di Profil.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _offWhite,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 448),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 24),
                        _buildNicknameInput(),
                        const SizedBox(height: 24),
                        _buildCategoryTabs(),
                        const SizedBox(height: 16),
                        _buildActivePanel(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _buildStickyFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.verified_user,
              size: 18,
              color: _safeEmerald,
            ),
            SizedBox(width: 8),
            Text(
              'CekLabel',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 20 / 15,
                color: _onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Progress Bar (Step 1 of 3)
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 8,
            width: double.infinity,
            color: _surfaceVariant,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: _darkSlate,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Atur Pantanganmu',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            height: 30 / 24,
            letterSpacing: -0.3,
            color: _onSurface,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pilih kondisi agar AI menyaring komposisi secara otomatis.',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 21 / 14,
            color: _onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildNicknameInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nama Panggilan',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            height: 18 / 13,
            color: _onSurface,
          ),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: _surfaceLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isNicknameFocused ? _darkSlate : _outlineVariant,
              width: _isNicknameFocused ? 1.5 : 1,
            ),
            boxShadow: _cardShadow,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 18,
                color: _onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _nicknameController,
                  focusNode: _nicknameFocusNode,
                  textInputAction: TextInputAction.done,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: _onSurface,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Masukkan namamu',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: _outline,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _surfaceVariant,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _outlineVariant),
      ),
      child: Row(
        children: ScanMode.values.map((mode) {
          final isSelected = mode == _selectedMode;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedMode = mode),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? _surfaceLowest : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x0D000000),
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  mode.shortLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 20 / 14,
                    color: isSelected ? _onSurface : _onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActivePanel() {
    return switch (_selectedMode) {
      ScanMode.food => _buildSectionsCard(
          firstTitle: 'Alergi & Pantangan',
          firstOptions: _foodAllergyOptions,
          firstSelected: _selectedFoodAllergies,
          secondTitle: 'Kondisi Pencernaan',
          secondOptions: _foodDigestiveOptions,
          secondSelected: _selectedFoodDigestive,
        ),
      ScanMode.skincare => _buildSectionsCard(
          firstTitle: 'Bahan Dihindari',
          firstOptions: _skincareAvoidOptions,
          firstSelected: _selectedSkincareAvoid,
          secondTitle: 'Kondisi Kulit',
          secondOptions: _skincareConditionOptions,
          secondSelected: _selectedSkincareConditions,
        ),
      ScanMode.medicine => _buildSectionsCard(
          firstTitle: 'Alergi Zat Aktif',
          firstOptions: _medicineAllergyOptions,
          firstSelected: _selectedMedicineAllergies,
          secondTitle: 'Kondisi Kesehatan',
          secondOptions: _medicineConditionOptions,
          secondSelected: _selectedMedicineConditions,
        ),
    };
  }

  Widget _buildSectionsCard({
    required String firstTitle,
    required List<String> firstOptions,
    required Set<String> firstSelected,
    required String secondTitle,
    required List<String> secondOptions,
    required Set<String> secondSelected,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _outlineVariant),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildChipSection(
            title: firstTitle,
            options: firstOptions,
            selected: firstSelected,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Divider(
              height: 1,
              thickness: 1,
              color: _outlineVariant,
            ),
          ),
          _buildChipSection(
            title: secondTitle,
            options: secondOptions,
            selected: secondSelected,
          ),
        ],
      ),
    );
  }

  Widget _buildChipSection({
    required String title,
    required List<String> options,
    required Set<String> selected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 20 / 15,
            color: _onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selected.contains(option);
            return _ProfileFilterChip(
              label: option,
              isSelected: isSelected,
              onTap: () => _toggleOption(selected, option),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStickyFooter() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _surfaceLowest,
        border: Border(
          top: BorderSide(color: _outlineVariant),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _handleSaveAndContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _darkSlate,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _darkSlate.withValues(alpha: 0.6),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 20 / 14,
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan & Mulai Scan'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isSaving ? null : _handleSkip,
                style: TextButton.styleFrom(
                  foregroundColor: _onSurfaceVariant,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 18 / 13,
                  ),
                ),
                child: const Text('Lewati dulu'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileFilterChip extends StatelessWidget {
  const _ProfileFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? _ProfileSetupScreenState._safeTint
          : _ProfileSetupScreenState._surfaceLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(
          color: isSelected
              ? _ProfileSetupScreenState._safeBorder
              : _ProfileSetupScreenState._outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: _ProfileSetupScreenState._safeEmerald,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 18 / 13,
                  color: isSelected
                      ? _ProfileSetupScreenState._lightSecondary
                      : _ProfileSetupScreenState._onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
