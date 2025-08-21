import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/user_model.dart';
import '../provider/user_provider.dart';

class UserActionButtons extends ConsumerWidget {
  final UserModel user;

  const UserActionButtons({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () async {
            await ref.read(userRepositoryProvider).deleteUser(user.id);
          },
        ),
        IconButton(
          icon: const Icon(Icons.edit, color: Colors.blue),
          onPressed: () {
            // Navigate to user edit screen
          },
        ),
        IconButton(
          icon: const Icon(Icons.bar_chart, color: Colors.green),
          onPressed: () {
            // Navigate to user activity screen
          },
        ),
      ],
    );
  }
}
