import "package:flutter_test/flutter_test.dart";
import "package:mockito/mockito.dart";
import "package:notifications/notifications.dart";
import "package:notifications/notifications_method_channel.dart";

import "notification_mock.mocks.dart";

void main() {
  test("test notification method channel initialize", () {
    MockMethodChannel channel = MockMethodChannel();
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);
    expect(methodChannelNotifications.delegate, null);
  });

  test("test setting callback from method channel", () {
    MockMethodChannel channel = MockMethodChannel();
    MockNotificationsDelegate delegate = MockNotificationsDelegate();
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);
    methodChannelNotifications.setCallBack(delegate);
    expect(methodChannelNotifications.delegate, delegate);
  });

  test("test getPermissionStatus from method channel", () async {
    MockMethodChannel channel = MockMethodChannel();
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);

    when(channel.invokeMethod<String>("getPermissionStatus"))
        .thenAnswer((realInvocation) => Future.value("authorized"));

    NotificationPermissionStatus status =
        await methodChannelNotifications.getPermissionStatus();
    expect(status, NotificationPermissionStatus.authorized);
    verify(channel.invokeMethod<String>("getPermissionStatus")).called(1);
  });

  test("test requestForNotificationPermission from method channel", () async {
    MockMethodChannel channel = MockMethodChannel();
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);

    when(channel.invokeMethod<String>("requestForNotificationPermission"))
        .thenAnswer((realInvocation) => Future.value("authorized"));

    NotificationPermissionStatus status =
        await methodChannelNotifications.requestForNotificationPermission();
    expect(status, NotificationPermissionStatus.authorized);
    verify(channel.invokeMethod<String>("requestForNotificationPermission"))
        .called(1);
  });

  test("test registerForNotification from method channel", () async {
    MockMethodChannel channel = MockMethodChannel();
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);
    when(channel.invokeMethod<String>("registerPushNotification"))
        .thenAnswer((realInvocation) => Future.value());
    await methodChannelNotifications.registerForNotification();
    verify(channel.invokeMethod<String>("registerPushNotification")).called(1);
  });

  test("test isRegisteredForNotifications from method channel", () async {
    MockMethodChannel channel = MockMethodChannel();
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);
    when(channel.invokeMethod<bool>("isRegisteredForNotifications"))
        .thenAnswer((realInvocation) => Future.value(true));
    bool status =
        await methodChannelNotifications.isRegisteredForNotifications();
    expect(status, true);
    verify(channel.invokeMethod<String>("isRegisteredForNotifications"))
        .called(1);
  });
}
