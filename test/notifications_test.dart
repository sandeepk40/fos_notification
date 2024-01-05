import "package:flutter_test/flutter_test.dart";
import "package:mockito/mockito.dart";
import "package:notifications/notifications.dart";

import "notification_mock.mocks.dart";

void main() {
  setUp(() {});

  test("test setting notification callback delegate", () {
    MockNotificationsPlatform platform = MockNotificationsPlatform();
    MockNotificationsDelegate delegate = MockNotificationsDelegate();
    Notifications notifications = Notifications(platform: platform);
    when(platform.setCallBack(delegate)).thenAnswer((realInvocation) {});
    notifications.setNotificationCallback(delegate);
    verify(platform.setCallBack(delegate)).called(1);
  });

  test("test get permission status", () async {
    MockNotificationsPlatform platform = MockNotificationsPlatform();
    Notifications notifications = Notifications(platform: platform);
    when(platform.getPermissionStatus()).thenAnswer((realInvocation) =>
        Future.value(NotificationPermissionStatus.authorized));
    NotificationPermissionStatus status =
        await notifications.getPermissionStatus();
    expect(status, NotificationPermissionStatus.authorized);
    verify(platform.getPermissionStatus()).called(1);
  });

  test("test request for permission", () async {
    MockNotificationsPlatform platform = MockNotificationsPlatform();
    Notifications notifications = Notifications(platform: platform);
    when(platform.requestForNotificationPermission()).thenAnswer(
        (realInvocation) =>
            Future.value(NotificationPermissionStatus.authorized));
    NotificationPermissionStatus status =
        await notifications.requestForNotificationPermission();
    expect(status, NotificationPermissionStatus.authorized);
    verify(platform.requestForNotificationPermission()).called(1);
  });

  test("test register for permission", () async {
    MockNotificationsPlatform platform = MockNotificationsPlatform();
    Notifications notifications = Notifications(platform: platform);
    when(platform.registerForNotification())
        .thenAnswer((realInvocation) => Future.value());
    await notifications.registerForRemoteNotification();
    verify(platform.registerForNotification()).called(1);
  });

  test("test is Registered for permission with true", () async {
    MockNotificationsPlatform platform = MockNotificationsPlatform();
    Notifications notifications = Notifications(platform: platform);
    when(platform.isRegisteredForNotifications())
        .thenAnswer((realInvocation) => Future.value(true));
    bool status = await notifications.isRegisteredForNotifications();
    expect(status, true);
    verify(platform.isRegisteredForNotifications()).called(1);
  });

  test("test is Registered for permission with false", () async {
    MockNotificationsPlatform platform = MockNotificationsPlatform();
    Notifications notifications = Notifications(platform: platform);
    when(platform.isRegisteredForNotifications())
        .thenAnswer((realInvocation) => Future.value(false));
    bool status = await notifications.isRegisteredForNotifications();
    expect(status, false);
    verify(platform.isRegisteredForNotifications()).called(1);
  });
}
