// lib/features/push_notification/provider/push_notification_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/push_notification_model.dart';

final pushNotificationProvider = Provider<PushNotificationService>((ref) {
  return PushNotificationService();
});

class PushNotificationService {
  Future<bool> sendNotification(PushNotification notification) async {
    // TODO: Replace with your backend API call or Firebase Cloud Messaging logic
    await Future.delayed(const Duration(seconds: 2));
    print('Sending notification: ${notification.title} to ${notification.targetUserType}');
    return true; // return success status
  }
}
