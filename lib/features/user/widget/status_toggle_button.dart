import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/user_model.dart';
import '../provider/user_provider.dart';

class StatusToggleButton extends ConsumerWidget {
  final UserModel user;

  const StatusToggleButton({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        await ref.read(userRepositoryProvider).deleteUser(user.id);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red, // or some default color
      ),
      child: const Text("Delete User"),  // Since you're deleting user here
    );
  }
}
