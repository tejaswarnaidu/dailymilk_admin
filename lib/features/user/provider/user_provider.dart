import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/user_model.dart';
import '../repository/user_repository.dart';

// Provider for UserRepository
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

// StreamProvider to get list of users from Firestore
final userListProvider = StreamProvider<List<UserModel>>((ref) {
  return ref.read(userRepositoryProvider).getUsersStream();
});
