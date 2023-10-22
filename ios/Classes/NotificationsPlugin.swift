
import Flutter
import UIKit

public class NotificationsPlugin: NSObject, FlutterPlugin, UNUserNotificationCenterDelegate {
    let center = UNUserNotificationCenter.current()
    let channel: FlutterMethodChannel

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "com.mahindra.mmfosl/notifications", binaryMessenger: registrar.messenger())
        let instance = NotificationsPlugin(channel)
        registrar.addMethodCallDelegate(instance, channel: channel)
        registrar.addApplicationDelegate(instance)
    }

    init(_ channel: FlutterMethodChannel) {
        self.channel = channel
        super.init()
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getPermissionStatus":
            getPermissionStatus { value in
                result(value)
            }
        case "requestForNotificationPermission":
            requestForNotificationPermission { value in
                result(value)
            }
        case "registerPushNotification":
            registerPushNotification()
        case "isRegisteredForNotifications":
            result(isRegisteredForNotifications())
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func registerPushNotification() {
        center.delegate = self
        DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }

    private func isRegisteredForNotifications() -> Bool {
        return UIApplication.shared.isRegisteredForRemoteNotifications
    }

    private func getPermissionStatus(completion: @escaping (String) -> Void) {
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .notDetermined:
                completion("notDetermined")
            case .authorized, .provisional, .ephemeral:
                completion("authorized")
            case .denied:
                completion("userDenied")
            default:
                completion("unknown")
            }
        }
    }

    private func requestForNotificationPermission(completion: @escaping (String) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if error != nil {
                // Handle the error here.
                completion("unknown")
                return
            }
            if granted {
                completion("authorized")
                return
            } else {
                completion("userDenied")
                return
            }
        }
    }

    public func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [AnyHashable: Any] = [:]) -> Bool {
        let remoteNotify = launchOptions[UIApplication.LaunchOptionsKey.remoteNotification] as? [String: Any]
        if remoteNotify != nil {
            channel.invokeMethod("didReceiveNotification", arguments: remoteNotify)
        }
        return true
    }

    public func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = convertTokenToString(deviceToken: deviceToken)
        channel.invokeMethod("didRegisterWithDeviceToken", arguments: token)
    }

    public func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        channel.invokeMethod("didFailedRegister", arguments: error.localizedDescription)
    }

    public func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) -> Bool {
        guard let pnsData = userInfo as NSDictionary? as? [String: Any] else { return false }
        channel.invokeMethod("didReceiveNotification", arguments: pnsData)
        return true
    }

    public func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        guard let pnsData = response.notification.request.content.userInfo as NSDictionary? as? [String: Any] else { return }
        channel.invokeMethod("didReceiveNotification", arguments: pnsData)
    }

    private func convertTokenToString(deviceToken: Data) -> String {
        let token = deviceToken.map {
            String(format: "%02.2hhx", $0)
        }.joined()
        return token
    }
}
