import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/profile_model.dart';
import '../provider/profile_provider.dart';

class ProfileForm extends ConsumerStatefulWidget {
  final Profile profile;

  const ProfileForm({required this.profile, super.key});

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  late TextEditingController _passwordController;
  late TextEditingController _mobileController;

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController(text: widget.profile.password);
    _mobileController = TextEditingController(text: widget.profile.mobile);
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  void _updateProfile() {
    ref.read(profileProvider.notifier).updatePassword(_passwordController.text);
    ref.read(profileProvider.notifier).updateMobile(_mobileController.text);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile Updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('User Name: ${widget.profile.username}', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),

        TextField(
          controller: _passwordController,
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
          ),
          obscureText: true,
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _mobileController,
          decoration: const InputDecoration(
            labelText: 'Mobile (With Country Code)',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 24),

        ElevatedButton(
          onPressed: _updateProfile,
          child: const Text('Update Profile'),
        ),
      ],
    );
  }
}
