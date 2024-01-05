import "package:flutter/services.dart";
import "package:plugin_platform_interface/plugin_platform_interface.dart";

import "notifications.dart";
import "notifications_method_channel.dart";

abstract class NotificationsPlatform extends PlatformInterface {
  /// Constructs a NotificationsPlatform.
  NotificationsPlatform() : super(token: _token);

  static final Object _token = Object();

  static NotificationsPlatform _instance = MethodChannelNotifications(
      methodChannel: MethodChannel("com.mahindra.mmfosl/notifications"));

  /// The default instance of [NotificationsPlatform] to use.
  ///
  /// Defaults to [MethodChannelNotifications].
  static NotificationsPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [NotificationsPlatform] when
  /// they register themselves.
  static set instance(NotificationsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  void setCallBack(NotificationsDelegate delegate);

  Future<NotificationPermissionStatus> getPermissionStatus();

  Future<NotificationPermissionStatus> requestForNotificationPermission();

  Future<void> registerForNotification();

  Future<bool> isRegisteredForNotifications();
}
