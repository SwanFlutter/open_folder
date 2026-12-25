import Flutter
import UIKit

public class OpenFolderPlugin: NSObject, FlutterPlugin, OpenFolderPluginApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = OpenFolderPlugin()
    OpenFolderPluginApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
  }

  public func getPlatformVersion() throws -> String {
    return "iOS " + UIDevice.current.systemVersion
  }

  @MainActor
  public func openFolder(path: String) async throws -> OpenFolderResult {
    let fileManager = FileManager.default
    var isDirectory: ObjCBool = false

    guard fileManager.fileExists(atPath: path, isDirectory: &isDirectory) else {
      return OpenFolderResult(
        type: .fileNotFound,
        message: "Path does not exist: \(path)"
      )
    }

    let url = URL(fileURLWithPath: path)
    let folderURL = isDirectory.boolValue ? url : url.deletingLastPathComponent()

    if #available(iOS 11.0, *) {
      if let filesURL = URL(string: "shareddocuments://\(folderURL.path)"),
         UIApplication.shared.canOpenURL(filesURL) {
        let opened = await UIApplication.shared.open(filesURL)
        if opened {
          return OpenFolderResult(
            type: .done,
            message: "Files app opened"
          )
        }
      }
    }

    return openFolderAlternative(folderPath: folderURL.path)
  }

  @MainActor
  private func openFolderAlternative(folderPath: String) -> OpenFolderResult {
    guard let topViewController = self.topViewController() else {
      return OpenFolderResult(
        type: .error,
        message: "Cannot display folder information on iOS"
      )
    }

    let alert = UIAlertController(
      title: "Folder Location",
      message: "Folder path: \(folderPath)\n\nOn iOS, folders cannot be opened directly. You can access this folder through the Files app.",
      preferredStyle: .alert
    )

    alert.addAction(UIAlertAction(title: "OK", style: .default))

    topViewController.present(alert, animated: true)

    return OpenFolderResult(
      type: .done,
      message: "Folder path shown to user"
    )
  }

  private func topViewController() -> UIViewController? {
    guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
          let window = windowScene.windows.first else {
      return nil
    }

    var topViewController = window.rootViewController
    while let presentedViewController = topViewController?.presentedViewController {
      topViewController = presentedViewController
    }

    return topViewController
  }
}
