import Flutter
import UIKit
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    private let appGroupId = "group.com.example.todoapp"

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)

        setupMethodChannel()

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    private func setupMethodChannel() {
        guard let controller = window?.rootViewController as? FlutterViewController else {
            return
        }

        let widgetChannel = FlutterMethodChannel(
            name: "com.example.todoapp/widget",
            binaryMessenger: controller.binaryMessenger
        )

        widgetChannel.setMethodCallHandler { [weak self] call, result in
            switch call.method {
            case "writeToAppGroup":
                self?.handleWriteToAppGroup(call: call, result: result)
            case "refreshWidget":
                self?.handleRefreshWidget(result: result)
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        let deepLinkChannel = FlutterMethodChannel(
            name: "com.example.todoapp/deeplink",
            binaryMessenger: controller.binaryMessenger
        )

        // Store channel for later use
        DeepLinkManager.shared.setChannel(deepLinkChannel)
    }

    private func handleWriteToAppGroup(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let key = args["key"] as? String,
              let value = args["value"] as? String else {
            result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
            return
        }

        if let userDefaults = UserDefaults(suiteName: appGroupId) {
            userDefaults.set(value, forKey: key)
            userDefaults.synchronize()
            result(nil)
        } else {
            result(FlutterError(code: "APP_GROUP_ERROR", message: "Failed to access app group", details: nil))
        }
    }

    private func handleRefreshWidget(result: @escaping FlutterResult) {
        if #available(iOS 14.0, *) {
            WidgetCenter.shared.reloadAllTimelines()
        }
        result(nil)
    }

    override func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey : Any] = [:]
    ) -> Bool {
        DeepLinkManager.shared.handleDeepLink(url)
        return super.application(app, open: url, options: options)
    }
}

class DeepLinkManager {
    static let shared = DeepLinkManager()
    private var channel: FlutterMethodChannel?

    private init() {}

    func setChannel(_ channel: FlutterMethodChannel) {
        self.channel = channel
    }

    func handleDeepLink(_ url: URL) {
        channel?.invokeMethod("handleDeepLink", arguments: url.absoluteString)
    }

    func toggleTodo(_ todoId: String) {
        channel?.invokeMethod("toggleTodo", arguments: todoId)
    }
}
