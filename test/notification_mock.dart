import "package:flutter/services.dart";
import "package:mockito/annotations.dart";
import "package:notifications/notifications_method_channel.dart";
import "package:notifications/notifications_platform_interface.dart";

@GenerateMocks(
    [NotificationsPlatform, NotificationsDelegate, MethodChannel, MethodCall])
void main() {}
