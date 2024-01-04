import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:notifications/notifications.dart";
import "package:notifications/notifications_method_channel.dart";
import "package:notifications/notifications_platform_interface.dart";
import "package:plugin_platform_interface/plugin_platform_interface.dart";

class MockNotificationsPlatform
    with MockPlatformInterfaceMixin
    implements NotificationsPlatform {
  @override
  Future<NotificationPermissionStatus> getPermissionStatus() {
    // TODO: implement getPermissionStatus
    throw UnimplementedError();
  }

  @override
  Future<bool> registerForNotification() {
    // TODO: implement registerForRemoteNotification
    throw UnimplementedError();
  }

  @override
  Future<NotificationPermissionStatus> requestForNotificationPermission() {
    // TODO: implement requestForNotificationPermission
    throw UnimplementedError();
  }

  @override
  Future<bool> isRegisteredForNotifications() {
    // TODO: implement isRegisteredForNotifications
    throw UnimplementedError();
  }

  @override
  void setCallBack(NotificationsDelegate delegate) {
    // TODO: implement setCallBack
  }

  // @override
  Future<void> testAadharSecureCode(String qrCodeData) {
    // TODO: implement testAadharSecureCode
    throw UnimplementedError();
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final NotificationsPlatform initialPlatform = NotificationsPlatform.instance;

  test("$MethodChannelNotifications is the default instance", () {
    expect(initialPlatform, isInstanceOf<MethodChannelNotifications>());
  });

  test("getPermissionStatus", () async {
    // Notifications notificationsPlugin = Notifications();
    MockNotificationsPlatform fakePlatform = MockNotificationsPlatform();
    NotificationsPlatform.instance = fakePlatform;

    // expect(await notificationsPlugin.getPermissionStatus(), 'Completed');
  });
}
