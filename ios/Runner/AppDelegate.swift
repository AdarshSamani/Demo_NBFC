import Flutter
import UIKit
import UserNotifications
import FirebaseMessaging

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    UNUserNotificationCenter.current().delegate = self
    application.registerForRemoteNotifications()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    Messaging.messaging().apnsToken = deviceToken
  }

  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable: Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    if let rootVC = UIApplication.shared.delegate?.window??.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: "pushapp/methods", binaryMessenger: rootVC.binaryMessenger)
      channel.invokeMethod("ping", arguments: nil)
    }
    completionHandler(.newData)
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let userInfo = response.notification.request.content.userInfo
    let actionId = response.actionIdentifier

    if let token = userInfo["click_token"] as? String,
       let rootVC = UIApplication.shared.delegate?.window??.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: "mehery_channel", binaryMessenger: rootVC.binaryMessenger)
      var args: [String: Any] = ["token": token, "event": "opened"]
      if actionId != UNNotificationDefaultActionIdentifier {
        args["event"] = "cta"
        args["ctaId"] = actionId
      }
      channel.invokeMethod("trackNotification", arguments: args)
    }

    completionHandler()
  }
}
