import "notifications_method_channel.dart";
import "notifications_platform_interface.dart";

class Notifications {
  void setNotificationCallback(NotificationsDelegate delegate) {
    NotificationsPlatform.instance.setCallBack(delegate);
  }

  Future<NotificationPermissionStatus> getPermissionStatus() {
    return NotificationsPlatform.instance.getPermissionStatus();
  }

  Future<NotificationPermissionStatus> requestForNotificationPermission() {
    return NotificationsPlatform.instance.requestForNotificationPermission();
  }

  Future<void> registerForRemoteNotification() async {
    NotificationsPlatform.instance.registerForNotification();
  }

  Future<bool> isRegisteredForNotifications() async {
    return NotificationsPlatform.instance.isRegisteredForNotifications();
  }
}

enum NotificationPermissionStatus {
  notDetermined,
  authorized,
  userDenied,
  unknown
}
