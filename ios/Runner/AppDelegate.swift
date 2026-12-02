import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SecurityChecks") {
      SecurityChecks.register(with: registrar)
    }
  }
}

class SecurityChecks: NSObject, FlutterPlugin {
  static let channelName = "com.schmiemandev.dvfa/security"

  private static let jailbreakPaths = [
    "/Applications/Cydia.app",
    "/Applications/Sileo.app",
    "/var/jb",
    "/bin/bash",
    "/usr/sbin/sshd",
    "/etc/apt",
    "/private/var/lib/apt/",
    "/Library/MobileSubstrate/MobileSubstrate.dylib",
  ]

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(SecurityChecks(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isDeviceCompromised":
      result(SecurityChecks.isDeviceJailbroken())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  static func isDeviceJailbroken() -> Bool {
    #if targetEnvironment(simulator)
      return false
    #else
      if jailbreakPaths.contains(where: { FileManager.default.fileExists(atPath: $0) }) {
        return true
      }
      // A sandboxed app must not be able to write outside its container.
      let probe = "/private/dvfa_jb_probe.txt"
      do {
        try "probe".write(toFile: probe, atomically: true, encoding: .utf8)
        try? FileManager.default.removeItem(atPath: probe)
        return true
      } catch {
        return false
      }
    #endif
  }
}
