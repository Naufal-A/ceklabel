import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import 'app_providers.dart';

class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    return ref.read(storageServiceProvider).loadProfile();
  }

  Future<void> updateNickname(String nickname) async {
    state = state.copyWith(nickname: nickname);
    await ref.read(storageServiceProvider).saveProfile(state);
  }

  Future<void> updateFoodProfile(FoodProfile food) async {
    state = state.copyWith(food: food);
    await ref.read(storageServiceProvider).saveProfile(state);
  }

  Future<void> updateSkincareProfile(SkincareProfile skincare) async {
    state = state.copyWith(skincare: skincare);
    await ref.read(storageServiceProvider).saveProfile(state);
  }

  Future<void> updateMedicineProfile(MedicineProfile medicine) async {
    state = state.copyWith(medicine: medicine);
    await ref.read(storageServiceProvider).saveProfile(state);
  }

  Future<void> updatePreferences({
    bool? aliasDetection,
    bool? conflictAlert,
  }) async {
    state = state.copyWith(
      aliasDetection: aliasDetection,
      conflictAlert: conflictAlert,
    );
    await ref.read(storageServiceProvider).saveProfile(state);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingCompleted: true);
    await ref.read(storageServiceProvider).saveProfile(state);
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);
