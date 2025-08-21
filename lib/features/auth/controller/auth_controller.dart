import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/auth_repository.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository());

final authControllerProvider = Provider((ref) {
  final repo = ref.read(authRepositoryProvider);
  return AuthController(repo);
});

class AuthController {
  final AuthRepository _repo;
  AuthController(this._repo);

  Future<void> signUpUser({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    await _repo.signUp(
      email: email,
      password: password,
      fullName: fullName,
      phone: phone,
    );
  }

  void logout(BuildContext context) {}
}
