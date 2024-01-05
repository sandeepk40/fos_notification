import "dart:convert";

import "package:flutter/foundation.dart";
import "package:flutter/services.dart";

import "notifications.dart";
import "notifications_platform_interface.dart";

mixin NotificationsDelegate {
  void onRegisteredWithToken(String token);

  void onFailedToRegisteredWithError(String error);

  void didReceivedNotification(Map<String, dynamic> pnsData);
}

/// An implementation of [NotificationsPlatform] that uses method channels.
class MethodChannelNotifications extends NotificationsPlatform {
  /// The method channel used to interact with the native platform.
  final MethodChannel methodChannel;
  NotificationsDelegate? _delegate;

  MethodChannelNotifications({required this.methodChannel}) {
    _startListingForMethodChannelCallback();
  }

  void _startListingForMethodChannelCallback() {
    methodChannel.setMethodCallHandler((call) async {
      if (kDebugMode) {
        print("Just received ${call.method} from platform");
      }
      if (call.method == "didRegisterWithDeviceToken") {
        String token = call.arguments as String;
        _delegate?.onRegisteredWithToken(token);
      } else if (call.method == "didFailedRegister") {
        String errorMessage = call.arguments as String;
        _delegate?.onFailedToRegisteredWithError(errorMessage);
      } else if (call.method == "didReceiveNotification") {
        try {
          Map<Object?, Object?> pnsData =
              call.arguments as Map<Object?, Object?>;
          var json = jsonEncode(pnsData);
          final Map<String, dynamic> data = jsonDecode(json);
          _delegate?.didReceivedNotification(data);
        } catch (e) {
          if (kDebugMode) {
            print(e.toString());
          }
        }
      } else {
        if (kDebugMode) {
          print("Method not implemented: ${call.method}");
        }
      }
    });
  }

  @override
  void setCallBack(NotificationsDelegate delegate) {
    _delegate = delegate;
  }

  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async {
    String? status =
        await methodChannel.invokeMethod<String>("getPermissionStatus");
    if (status != null && status.isNotEmpty) {
      return NotificationPermissionStatus.values.byName(status);
    }
    return NotificationPermissionStatus.unknown;
  }

  @override
  Future<NotificationPermissionStatus>
      requestForNotificationPermission() async {
    String? status = await methodChannel
        .invokeMethod<String>("requestForNotificationPermission");
    if (status != null && status.isNotEmpty) {
      return NotificationPermissionStatus.values.byName(status);
    }
    return NotificationPermissionStatus.unknown;
  }

  @override
  Future<void> registerForNotification() async {
    await methodChannel.invokeMethod("registerPushNotification");
  }

  @override
  Future<bool> isRegisteredForNotifications() async {
    return await methodChannel
            .invokeMethod<bool>("isRegisteredForNotifications") ??
        false;
  }

  @visibleForTesting
  NotificationsDelegate? get delegate => _delegate;
}
