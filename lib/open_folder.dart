import 'open_folder_platform_interface.dart';

export 'open_folder_platform_interface.dart' show OpenFolderResult, ResultType;

typedef OpenResult = OpenFolderResult;

extension OpenResultX on OpenFolderResult {
  bool get isSuccess => type == ResultType.done;
  bool get isError =>
      type == ResultType.error ||
      type == ResultType.fileNotFound ||
      type == ResultType.noAppToOpen ||
      type == ResultType.permissionDenied;

  bool get isFileNotFound => type == ResultType.fileNotFound;
  bool get isPermissionDenied =>
      type == ResultType.permissionDenied ||
      (message?.toLowerCase().contains('permission') ?? false);
  bool get isNoAppToOpen => type == ResultType.noAppToOpen;
}

class OpenFolder {
  Future<String?> getPlatformVersion() {
    return OpenFolderPlatform.instance.getPlatformVersion();
  }

  /// Opens the specified folder or containing directory of a file.
  static Future<OpenFolderResult> openFolder(String path) {
    return OpenFolderPlatform.instance.openFolder(path);
  }
}
