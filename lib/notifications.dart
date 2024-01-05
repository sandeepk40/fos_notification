import "notifications_method_channel.dart";
import "notifications_platform_interface.dart";

class Notifications {
  final NotificationsPlatform platform;

  Notifications({required this.platform});

  void setNotificationCallback(NotificationsDelegate delegate) {
    platform.setCallBack(delegate);
  }

  Future<NotificationPermissionStatus> getPermissionStatus() {
    return platform.getPermissionStatus();
  }

  Future<NotificationPermissionStatus> requestForNotificationPermission() {
    return platform.requestForNotificationPermission();
  }

  Future<void> registerForRemoteNotification() async {
    platform.registerForNotification();
  }

  Future<bool> isRegisteredForNotifications() async {
    return platform.isRegisteredForNotifications();
  }
}

enum NotificationPermissionStatus {
  notDetermined,
  authorized,
  userDenied,
  unknown
}
