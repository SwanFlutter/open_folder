/// Utilities for opening a folder or revealing a file in the system file
/// manager.
///
/// Import this library to use [OpenFolder], [OpenFolderResult], and
/// [ResultType].
///
/// ```dart
/// import 'package:open_folder/open_folder.dart';
///
/// Future<void> revealFolder() async {
///   final result = await OpenFolder.openFolder('/path/to/folder');
///
///   if (result.isSuccess) {
///     print('Opened successfully');
///   } else {
///     print('Could not open folder: ${result.message}');
///   }
/// }
/// ```
library;

import 'open_folder_platform_interface.dart';

export 'open_folder_platform_interface.dart' show OpenFolderResult, ResultType;

/// A short alias for [OpenFolderResult].
///
/// Use this alias when declaring a variable or return type for an operation
/// result:
///
/// ```dart
/// Future<OpenResult> revealFolder(String path) {
///   return OpenFolder.openFolder(path);
/// }
/// ```
typedef OpenResult = OpenFolderResult;

/// Convenience status checks for an [OpenFolderResult].
///
/// These getters let callers check common outcomes without comparing
/// [OpenFolderResult.type] directly.
extension OpenResultX on OpenFolderResult {
  /// Whether the folder operation completed successfully.
  ///
  /// This is `true` only when [OpenFolderResult.type] is [ResultType.done].
  bool get isSuccess => type == ResultType.done;

  /// Whether the operation ended with a failure status.
  ///
  /// This is `true` for [ResultType.error], [ResultType.fileNotFound],
  /// [ResultType.noAppToOpen], or [ResultType.permissionDenied].
  bool get isError =>
      type == ResultType.error ||
      type == ResultType.fileNotFound ||
      type == ResultType.noAppToOpen ||
      type == ResultType.permissionDenied;

  /// Whether the requested file or folder could not be found.
  bool get isFileNotFound => type == ResultType.fileNotFound;

  /// Whether access was denied or the result message mentions a permission.
  bool get isPermissionDenied =>
      type == ResultType.permissionDenied ||
      (message?.toLowerCase().contains('permission') ?? false);

  /// Whether no compatible file manager application was available.
  bool get isNoAppToOpen => type == ResultType.noAppToOpen;
}

/// Opens folders and reveals file locations using the platform file manager.
///
/// Call [openFolder] with a folder path or a file path. For a file path, the
/// plugin opens its containing folder and selects the file where supported.
///
/// ```dart
/// final result = await OpenFolder.openFolder('/path/to/report.pdf');
/// if (result.isSuccess) {
///   print('File location opened');
/// } else if (result.isFileNotFound) {
///   print('The file or folder does not exist');
/// } else {
///   print('Unable to open the location: ${result.message}');
/// }
/// ```
class OpenFolder {
  /// Returns the version string reported by the host platform.
  ///
  /// The result is `null` if the platform implementation has no version
  /// string to provide.
  Future<String?> getPlatformVersion() {
    return OpenFolderPlatform.instance.getPlatformVersion();
  }

  /// Opens [path] in the system file manager.
  ///
  /// Pass a folder path to open that folder, or a file path to open its
  /// containing folder. On desktop platforms that support it, the file is
  /// selected or highlighted. On Android and iOS, its containing folder is
  /// opened.
  ///
  /// The returned [OpenFolderResult] describes the outcome. Check
  /// [OpenResultX.isSuccess] or the other convenience getters in [OpenResultX]
  /// to handle it.
  ///
  /// ```dart
  /// final OpenFolderResult result =
  ///     await OpenFolder.openFolder('/path/to/folder_or_file');
  ///
  /// if (result.isSuccess) {
  ///   print('Opened successfully');
  /// } else if (result.isPermissionDenied) {
  ///   print('Permission denied: ${result.message}');
  /// } else {
  ///   print('Failed (${result.type.name}): ${result.message}');
  /// }
  /// ```
  static Future<OpenFolderResult> openFolder(String path) {
    return OpenFolderPlatform.instance.openFolder(path);
  }
}
