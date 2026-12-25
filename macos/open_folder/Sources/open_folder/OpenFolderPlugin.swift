import Cocoa
import FlutterMacOS

public class OpenFolderPlugin: NSObject, FlutterPlugin, OpenFolderPluginApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = OpenFolderPlugin()
    OpenFolderPluginApiSetup.setUp(binaryMessenger: registrar.messenger, api: instance)
  }

  public func getPlatformVersion() throws -> String {
    return "macOS " + ProcessInfo.processInfo.operatingSystemVersionString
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

    let targetURL = URL(fileURLWithPath: path)

    if isDirectory.boolValue {
      let success = NSWorkspace.shared.open(targetURL)
      if success {
        return OpenFolderResult(
          type: .done,
          message: "Folder opened in Finder"
        )
      } else {
        let selectSuccess = NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: targetURL.path)
        if selectSuccess {
          return OpenFolderResult(
            type: .done,
            message: "Folder selected in Finder"
          )
        }
      }
    } else {
      let success = NSWorkspace.shared.selectFile(targetURL.path, inFileViewerRootedAtPath: "")
      if success {
        return OpenFolderResult(
          type: .done,
          message: "File revealed in Finder"
        )
      } else {
        let parentURL = targetURL.deletingLastPathComponent()
        if NSWorkspace.shared.open(parentURL) {
          return OpenFolderResult(
            type: .done,
            message: "Parent folder opened in Finder"
          )
        }
      }
    }

    return OpenFolderResult(
      type: .error,
      message: "Failed to open folder or reveal file in Finder"
    )
  }
}
