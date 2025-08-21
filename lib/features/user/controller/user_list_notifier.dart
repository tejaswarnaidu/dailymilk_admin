import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/user_model.dart';
import '../repository/user_repository.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

// StreamProvider listens to Firestore real-time updates
final userListStreamProvider = StreamProvider<List<UserModel>>((ref) {
  final repo = ref.read(userRepositoryProvider);
  return repo.getUsersStream();
});
