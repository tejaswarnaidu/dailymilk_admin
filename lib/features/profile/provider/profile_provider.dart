import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/profile_model.dart';

final profileProvider = StateNotifierProvider<ProfileNotifier, Profile>((ref) {
  // Load initial profile, e.g., from API or local storage
  return ProfileNotifier(Profile(username: 'admin', password: 'admin@123', mobile: '+917276465975'));
});

class ProfileNotifier extends StateNotifier<Profile> {
  ProfileNotifier(Profile state) : super(state);

  void updatePassword(String newPassword) {
    state = state.copyWith(password: newPassword);
  }

  void updateMobile(String newMobile) {
    state = state.copyWith(mobile: newMobile);
  }

// Add save/update API call if needed
}
