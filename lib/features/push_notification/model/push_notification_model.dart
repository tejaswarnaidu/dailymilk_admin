// lib/features/push_notification/model/push_notification_model.dart

class PushNotification {
  final String title;
  final String message;
  final String? imageUrl;
  final String targetUserType;

  PushNotification({
    required this.title,
    required this.message,
    this.imageUrl,
    required this.targetUserType,
  });
}
