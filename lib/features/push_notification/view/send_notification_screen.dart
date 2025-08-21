// lib/features/push_notification/view/send_notification_screen.dart

import 'package:flutter/material.dart';
import '../widget/notification_form.dart';

class SendNotificationScreen extends StatelessWidget {
  const SendNotificationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Notification'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: NotificationForm(),
      ),
    );
  }
}
