import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mockito/mockito.dart";
import "package:notifications/notifications.dart";
import "package:notifications/notifications_method_channel.dart";

import "notification_mock.mocks.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  test("test unknown method from method channel with delegate callback",
      () async {
    MockNotificationsDelegate delegate = MockNotificationsDelegate();
    const MethodCodec jsonMethod = JSONMethodCodec();
    const MethodChannel channel = MethodChannel("test_channel", jsonMethod);
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);
    methodChannelNotifications.setCallBack(delegate);
    final ByteData call =
        jsonMethod.encodeMethodCall(const MethodCall("unknown", "test_token"));
    await TestDefaultBinaryMessengerBinding.instance?.defaultBinaryMessenger
        .handlePlatformMessage("test_channel", call, (ByteData? result) {});
    verifyNever(methodChannelNotifications.delegate
        ?.onRegisteredWithToken("test_token"));
  });

  test(
      "test didRegisterWithDeviceToken from method channel with delegate callback",
      () async {
    MockNotificationsDelegate delegate = MockNotificationsDelegate();
    const MethodCodec jsonMethod = JSONMethodCodec();
    const MethodChannel channel = MethodChannel("test_channel", jsonMethod);
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);
    methodChannelNotifications.setCallBack(delegate);
    final ByteData call = jsonMethod.encodeMethodCall(
        const MethodCall("didRegisterWithDeviceToken", "test_token"));
    await TestDefaultBinaryMessengerBinding.instance?.defaultBinaryMessenger
        .handlePlatformMessage("test_channel", call, (ByteData? result) {});
    verify(methodChannelNotifications.delegate
            ?.onRegisteredWithToken("test_token"))
        .called(1);
  });

  test("test didFailedRegister from method channel with delegate callback",
      () async {
    MockNotificationsDelegate delegate = MockNotificationsDelegate();
    const MethodCodec jsonMethod = JSONMethodCodec();
    const MethodChannel channel = MethodChannel("test_channel", jsonMethod);
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);
    methodChannelNotifications.setCallBack(delegate);
    final ByteData call = jsonMethod.encodeMethodCall(
        const MethodCall("didFailedRegister", "Error_register"));
    await TestDefaultBinaryMessengerBinding.instance?.defaultBinaryMessenger
        .handlePlatformMessage("test_channel", call, (ByteData? result) {});
    verify(methodChannelNotifications.delegate
            ?.onFailedToRegisteredWithError("Error_register"))
        .called(1);
  });

  test("test didReceiveNotification from method channel with delegate callback",
      () async {
    MockNotificationsDelegate delegate = MockNotificationsDelegate();
    const MethodCodec jsonMethod = JSONMethodCodec();
    const MethodChannel channel = MethodChannel("test_channel", jsonMethod);
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);
    methodChannelNotifications.setCallBack(delegate);
    final ByteData call = jsonMethod.encodeMethodCall(
        const MethodCall("didReceiveNotification", {"test": "data"}));
    await TestDefaultBinaryMessengerBinding.instance?.defaultBinaryMessenger
        .handlePlatformMessage("test_channel", call, (ByteData? result) {});
    verify(methodChannelNotifications.delegate
        ?.didReceivedNotification({"test": "data"})).called(1);
  });

  test(
      "test didReceiveNotification from method channel with delegate callback with wrong JSON",
      () async {
    MockNotificationsDelegate delegate = MockNotificationsDelegate();
    const MethodCodec jsonMethod = JSONMethodCodec();
    const MethodChannel channel = MethodChannel("test_channel", jsonMethod);
    MethodChannelNotifications methodChannelNotifications =
        MethodChannelNotifications(methodChannel: channel);
    methodChannelNotifications.setCallBack(delegate);
    final ByteData call = jsonMethod.encodeMethodCall(
        const MethodCall("didReceiveNotification", "{'test':}"));
    await TestDefaultBinaryMessengerBinding.instance?.defaultBinaryMessenger
        .handlePlatformMessage("test_channel", call, (ByteData? result) {});
    verifyNever(methodChannelNotifications.delegate
        ?.didReceivedNotification({"test": "data"}));
  });
}
