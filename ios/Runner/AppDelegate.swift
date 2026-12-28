import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var shareChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BeedoShareChannel") {
      let channel = FlutterMethodChannel(
        name: "com.beedo.beedo_score/share",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard call.method == "shareLink" else {
          result(FlutterMethodNotImplemented)
          return
        }
        let args = call.arguments as? [String: Any]
        let text = args?["text"] as? String ?? ""
        let urlString = args?["url"] as? String

        var items: [Any] = []
        if !text.isEmpty {
          items.append(text)
        }
        if let urlString = urlString, let url = URL(string: urlString) {
          items.append(url)
        }
        guard !items.isEmpty else {
          result(false)
          return
        }

        DispatchQueue.main.async {
          guard let presenter = self?.topViewController() else {
            result(false)
            return
          }
          let activityVC = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
          )
          if let popover = activityVC.popoverPresentationController {
            popover.sourceView = presenter.view
            popover.sourceRect = CGRect(
              x: presenter.view.bounds.midX,
              y: presenter.view.bounds.midY,
              width: 0,
              height: 0
            )
            popover.permittedArrowDirections = []
          }
          presenter.present(activityVC, animated: true) {
            result(true)
          }
        }
      }
      self.shareChannel = channel
    }
  }

  private func topViewController() -> UIViewController? {
    let activeScenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
    let keyWindow = activeScenes
      .flatMap { $0.windows }
      .first { $0.isKeyWindow } ?? activeScenes.first?.windows.first
    var controller = keyWindow?.rootViewController
    while let presented = controller?.presentedViewController {
      controller = presented
    }
    return controller
  }
}
