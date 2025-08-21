// lib/features/push_notification/widget/notification_form.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/push_notification_model.dart';
import '../provider/push_notification_provider.dart';
import 'user_type_dropdown.dart';

class NotificationForm extends ConsumerStatefulWidget {
  const NotificationForm({Key? key}) : super(key: key);

  @override
  ConsumerState<NotificationForm> createState() => _NotificationFormState();
}

class _NotificationFormState extends ConsumerState<NotificationForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  String _selectedUserType = 'All Users';

  bool _isSending = false;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Notification Title'),
            validator: (value) => (value == null || value.isEmpty) ? 'Please enter a title' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _messageController,
            decoration: const InputDecoration(labelText: 'Notification Message'),
            maxLines: 3,
            validator: (value) => (value == null || value.isEmpty) ? 'Please enter a message' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _imageUrlController,
            decoration: const InputDecoration(
              labelText: 'Notification Image URL (Optional)',
            ),
          ),
          const SizedBox(height: 16),
          UserTypeDropdown(
            selectedUserType: _selectedUserType,
            onChanged: (value) {
              setState(() {
                _selectedUserType = value!;
              });
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSending ? null : _sendNotification,
            child: _isSending
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Send Notification'),
          ),
        ],
      ),
    );
  }

  Future<void> _sendNotification() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSending = true;
      });

      final notification = PushNotification(
        title: _titleController.text.trim(),
        message: _messageController.text.trim(),
        imageUrl: _imageUrlController.text.trim().isEmpty ? null : _imageUrlController.text.trim(),
        targetUserType: _selectedUserType,
      );

      final service = ref.read(pushNotificationProvider);

      final success = await service.sendNotification(notification);

      setState(() {
        _isSending = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? 'Notification sent successfully!'
              : 'Failed to send notification.'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );

      if (success) {
        _formKey.currentState!.reset();
        _titleController.clear();
        _messageController.clear();
        _imageUrlController.clear();
        setState(() {
          _selectedUserType = 'All Users';
        });
      }
    }
  }
}
