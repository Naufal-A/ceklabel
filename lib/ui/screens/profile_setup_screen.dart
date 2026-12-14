import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_tokens.dart';
import '../../providers/appearance_provider.dart';
import '../../models/user_profile.dart';
import '../../providers/profile_provider.dart';
import '../widgets/cl_widgets.dart';

/// Layar "Atur Pantanganmu" (onboarding + edit profil).
/// Satu layar memuat tiga panel: Makanan, Skincare, Obat.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  static const _tabs = ['Makanan', 'Skincare', 'Obat'];

  final _nickname = TextEditingController();
  final _note = TextEditingController();
  final _notes = ['', '', ''];

  int _tab = 0;
  bool _saving = false;
  bool _loaded = false;

  final Set<String> _foodAllergies = {};
  final Set<String> _foodStomach = {};
  final Set<String> _skinAvoid = {};
  final Set<String> _skinTypes = {};
  final Set<String> _medAllergies = {};
  final Set<String> _medConditions = {};

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    _nickname.text = profile.nickname;
    _foodAllergies.addAll(profile.food.allergies);
    _foodAllergies.addAll(profile.food.dietRestrictions);
    _foodStomach.addAll(profile.food.stomachSensitivities);
    _skinAvoid.addAll(profile.skincare.avoidIngredients);
    _skinTypes.addAll(profile.skincare.skinTypes);
    _medAllergies.addAll(profile.medicine.activeIngredientAllergies);
    _medConditions.addAll(profile.medicine.conditions);
    _notes[0] = profile.food.note;
    _notes[1] = profile.skincare.note;
    _notes[2] = profile.medicine.note;
    _note.text = _notes[0];
    _loaded = true;
  }

  @override
  void dispose() {
    _nickname.dispose();
    _note.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    if (index == _tab) return;
    _notes[_tab] = _note.text;
    setState(() {
      _tab = index;
      _note.text = _notes[index];
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    _notes[_tab] = _note.text;

    final notifier = ref.read(profileProvider.notifier);
    final current = ref.read(profileProvider);
    final dietOnly = {'Pemanis Buatan', 'Tinggi Gula'};

    await notifier.updateNickname(_nickname.text.trim());
    await notifier.updateFoodProfile(
      FoodProfile(
        allergies: _foodAllergies.difference(dietOnly).toList(),
        stomachSensitivities: _foodStomach.toList(),
        dietRestrictions: _foodAllergies.intersection(dietOnly).toList(),
        customBlacklist: current.food.customBlacklist,
        note: _notes[0].trim(),
      ),
    );
    await notifier.updateSkincareProfile(
      SkincareProfile(
        skinTypes: _skinTypes.toList(),
        avoidIngredients: _skinAvoid.toList(),
        customBlacklist: current.skincare.customBlacklist,
        note: _notes[1].trim(),
      ),
    );
    await notifier.updateMedicineProfile(
      MedicineProfile(
        conditions: _medConditions.toList(),
        activeIngredientAllergies: _medAllergies.toList(),
        specialNeeds: current.medicine.specialNeeds,
        customBlacklist: current.medicine.customBlacklist,
        note: _notes[2].trim(),
      ),
    );
    await notifier.completeOnboarding();

    if (!mounted) return;
    setState(() => _saving = false);
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(darkModeProvider);
    assert(_loaded);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: AppCanvas(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.pageMargin,
                  AppSpace.xl,
                  AppSpace.pageMargin,
                  AppSpace.section,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        BrandBadge(style: AppType.titleMd),
                        const Spacer(),
                        ClPill('STEP ${_tab + 1}/3'),
                      ],
                    ),
                    const SizedBox(height: AppSpace.md),
                    ClStepProgress(
                      value: (_tab + 1) / 3,
                      semanticLabel: 'Langkah ${_tab + 1} dari 3',
                    ),
                    const SizedBox(height: AppSpace.md),
                    Text('Atur Pantanganmu', style: AppType.headlineMobile),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      'Pilih kondisi agar AI menyaring komposisi secara otomatis.',
                      style: AppType.bodyMd.copyWith(color: AppColors.inkMuted),
                    ),
                    const SizedBox(height: AppSpace.section),
                    Text('Nama Panggilan', style: AppType.labelMd),
                    const SizedBox(height: AppSpace.xs),
                    ClField(
                      icon: Icons.person,
                      child: TextField(
                        controller: _nickname,
                        textCapitalization: TextCapitalization.words,
                        style: AppType.bodyMd.copyWith(fontSize: 16),
                        decoration: InputDecoration.collapsed(
                          hintText: 'Masukkan namamu',
                          hintStyle: AppType.bodyMd.copyWith(
                            fontSize: 16,
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.section),
                    ClSegmentedTabs(
                      labels: _tabs,
                      index: _tab,
                      onChanged: _switchTab,
                      fontSize: 14,
                      semanticLabel: 'Kategori produk',
                    ),
                    const SizedBox(height: AppSpace.lg),
                    AnimatedSwitcher(
                      duration: clMotion(
                        context,
                        const Duration(milliseconds: 200),
                      ),
                      switchInCurve: const Cubic(0.2, 0, 0, 1),
                      child: switch (_tab) {
                        0 => _foodPanel(),
                        1 => _skincarePanel(),
                        _ => _medicinePanel(),
                      },
                    ),
                    const SizedBox(height: AppSpace.section),
                    _noteField(),
                  ],
                ),
              ),
            ),
            _footer(),
          ],
        ),
      ),
    );
  }

  Widget _panelCard(List<Widget> sections) {
    final children = <Widget>[];
    for (var i = 0; i < sections.length; i++) {
      if (i > 0) {
        children.add(
          Divider(height: AppSpace.section, color: AppColors.hairline),
        );
      }
      children.add(sections[i]);
    }
    return ClCard(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _section(String title, List<(String, Set<String>)> chips) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppType.titleMd),
        const SizedBox(height: AppSpace.md),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            for (final (label, group) in chips)
              ClFilterChip(
                label: label,
                selected: group.contains(label),
                onTap: () => setState(() {
                  if (!group.remove(label)) group.add(label);
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _foodPanel() {
    return _panelCard([
      _section('Alergi & Pantangan', [
        ('Kacang', _foodAllergies),
        ('Susu / Laktosa', _foodAllergies),
        ('Seafood', _foodAllergies),
        ('Gluten', _foodAllergies),
        ('Pemanis Buatan', _foodAllergies),
        ('Tinggi Gula', _foodAllergies),
      ]),
      _section('Kondisi Pencernaan', [
        ('Asam Lambung / GERD', _foodStomach),
        ('Maag Akut', _foodStomach),
        ('Sensitif Kafein', _foodStomach),
        ('Hipertensi', _foodStomach),
      ]),
    ]);
  }

  Widget _skincarePanel() {
    return _panelCard([
      _section('Bahan Dihindari', [
        ('Alkohol Denat', _skinAvoid),
        ('Paraben', _skinAvoid),
        ('Fragrance / Parfum', _skinAvoid),
        ('SLS / SLES', _skinAvoid),
        ('Retinol', _skinAvoid),
      ]),
      _section('Kondisi Kulit', [
        ('Kulit Sensitif', _skinTypes),
        ('Rentan Jerawat', _skinTypes),
        ('Ibu Hamil', _skinTypes),
      ]),
    ]);
  }

  Widget _medicinePanel() {
    return _panelCard([
      _section('Alergi Zat Aktif', [
        ('Penisilin', _medAllergies),
        ('Aspirin / NSAID', _medAllergies),
        ('Sulfa', _medAllergies),
      ]),
      _section('Kondisi Kesehatan', [
        ('Gangguan Ginjal', _medConditions),
        ('Ibu Menyusui', _medConditions),
        ('Diabetes', _medConditions),
      ]),
    ]);
  }

  Widget _noteField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Keluhan Tambahan', style: AppType.labelMd),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '(Opsional)',
                style: AppType.labelMd.copyWith(
                  color: AppColors.inkMuted,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            Text(
              '${_note.text.length}/250',
              style: AppType.monoSm.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xs),
        ClField(
          icon: Icons.edit_note,
          alignTop: true,
          child: TextField(
            controller: _note,
            maxLines: 3,
            maxLength: 250,
            buildCounter: (
              _, {
              required currentLength,
              required isFocused,
              maxLength,
            }) => null,
            onChanged: (_) => setState(() {}),
            style: AppType.bodyMd.copyWith(fontSize: 16),
            decoration: InputDecoration.collapsed(
              hintText: 'Ceritakan keluhan atau pantanganmu, mis. maag kambuh saat pedas.',
              hintStyle: AppType.bodyMd.copyWith(
                fontSize: 16,
                color: AppColors.inkMuted,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          'AI akan memprioritaskan catatan ini saat memeriksa komposisi produk.',
          style: AppType.labelMd.copyWith(
            color: AppColors.inkMuted,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _footer() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      padding: EdgeInsets.only(
        left: AppSpace.pageMargin,
        right: AppSpace.pageMargin,
        top: AppSpace.lg,
        bottom: AppSpace.xl + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        children: [
          ClPrimaryButton(
            label: _saving ? 'Menyimpan...' : 'Simpan & Mulai Scan',
            onPressed: _saving ? null : _save,
          ),
          const SizedBox(height: AppSpace.sm),
          ClGhostButton(
            label: 'Lewati dulu',
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
