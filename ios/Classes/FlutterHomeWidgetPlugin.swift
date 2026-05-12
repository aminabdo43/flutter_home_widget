import Flutter
import UIKit
import WidgetKit

public class FlutterHomeWidgetPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    static let deviceLockedKey = "flutter_home_widget.device_locked"

    private var appGroupId: String?
    private var eventSink: FlutterEventSink?
    private var pendingInitialUri: String?
    private var bufferedTaps: [String] = []

    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = FlutterHomeWidgetPlugin()

        let methodChannel = FlutterMethodChannel(
            name: "flutter_home_widget",
            binaryMessenger: registrar.messenger()
        )
        registrar.addMethodCallDelegate(instance, channel: methodChannel)

        let eventChannel = FlutterEventChannel(
            name: "flutter_home_widget/events",
            binaryMessenger: registrar.messenger()
        )
        eventChannel.setStreamHandler(instance)

        registrar.addApplicationDelegate(instance)
    }

    // MARK: - FlutterPlugin

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setAppGroupId":
            guard let args = call.arguments as? [String: Any],
                  let groupId = args["groupId"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENTS",
                                    message: "groupId is required",
                                    details: nil))
                return
            }
            self.appGroupId = groupId
            result(nil)

        case "saveData":
            guard let args = call.arguments as? [String: Any],
                  let key = args["key"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENTS",
                                    message: "key is required",
                                    details: nil))
                return
            }
            guard let defaults = sharedDefaults(result: result) else { return }
            let value = args["value"]
            if value == nil || value is NSNull {
                defaults.removeObject(forKey: key)
            } else {
                defaults.set(value, forKey: key)
            }
            result(true)

        case "getData":
            guard let args = call.arguments as? [String: Any],
                  let key = args["key"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENTS",
                                    message: "key is required",
                                    details: nil))
                return
            }
            guard let defaults = sharedDefaults(result: result) else { return }
            result(defaults.object(forKey: key))

        case "reloadWidget":
            let args = call.arguments as? [String: Any]
            let kind = args?["iOSName"] as? String
            if #available(iOS 14.0, *) {
                if let kind = kind {
                    WidgetCenter.shared.reloadTimelines(ofKind: kind)
                } else {
                    WidgetCenter.shared.reloadAllTimelines()
                }
                result(true)
            } else {
                result(false)
            }

        case "initialLaunchUri":
            let uri = pendingInitialUri
            pendingInitialUri = nil
            result(uri)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - FlutterStreamHandler

    public func onListen(withArguments arguments: Any?,
                         eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        bufferedTaps.forEach { events($0) }
        bufferedTaps.removeAll()
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }

    // MARK: - URL forwarding (widget taps)

    public func application(_ application: UIApplication,
                            open url: URL,
                            options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        forward(url: url, isInitialLaunch: false)
        return false
    }

    public func application(_ application: UIApplication,
                            didFinishLaunchingWithOptions launchOptions:
                            [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        if let url = launchOptions?[.url] as? URL {
            forward(url: url, isInitialLaunch: true)
        }
        return true
    }

    private func forward(url: URL, isInitialLaunch: Bool) {
        let urlString = url.absoluteString
        if isInitialLaunch {
            pendingInitialUri = urlString
        }
        if let sink = eventSink {
            sink(urlString)
        } else {
            bufferedTaps.append(urlString)
        }
    }

    // MARK: - Device-lock state

    public func applicationProtectedDataWillBecomeUnavailable(_ application: UIApplication) {
        setDeviceLocked(true)
    }

    public func applicationProtectedDataDidBecomeAvailable(_ application: UIApplication) {
        setDeviceLocked(false)
    }

    public func applicationDidBecomeActive(_ application: UIApplication) {
        setDeviceLocked(false)
    }

    private func setDeviceLocked(_ locked: Bool) {
        guard let defaults = UserDefaults(suiteName: appGroupId ?? "") else { return }
        defaults.set(locked, forKey: FlutterHomeWidgetPlugin.deviceLockedKey)
        if #available(iOS 14.0, *) {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    // MARK: - Helpers

    private func sharedDefaults(result: @escaping FlutterResult) -> UserDefaults? {
        guard let groupId = appGroupId, !groupId.isEmpty else {
            result(FlutterError(code: "NO_APP_GROUP",
                                message: "setAppGroupId() must be called before this method",
                                details: nil))
            return nil
        }
        guard let defaults = UserDefaults(suiteName: groupId) else {
            result(FlutterError(code: "APP_GROUP_UNAVAILABLE",
                                message: "Could not open UserDefaults for suite \(groupId). " +
                                         "Verify the App Group is added to both the host app and widget extension entitlements.",
                                details: nil))
            return nil
        }
        return defaults
    }
}

/// Helper exposed to widget extensions for reading App Group values without
/// re-implementing `UserDefaults(suiteName:)` boilerplate.
public final class FlutterHomeWidgetReader {
    private let defaults: UserDefaults?

    public init(appGroupId: String) {
        self.defaults = UserDefaults(suiteName: appGroupId)
    }

    public func string(_ key: String) -> String? { defaults?.string(forKey: key) }
    public func int(_ key: String) -> Int? { defaults?.object(forKey: key) as? Int }
    public func double(_ key: String) -> Double? { defaults?.object(forKey: key) as? Double }
    public func bool(_ key: String) -> Bool? { defaults?.object(forKey: key) as? Bool }

    /// `true` when the host app last reported the device as locked / protected
    /// data unavailable. Use this to render a fallback view from your widget
    /// extension when the App Group contents may be stale or empty.
    public var isDeviceLocked: Bool {
        defaults?.bool(forKey: FlutterHomeWidgetPlugin.deviceLockedKey) ?? false
    }
}
