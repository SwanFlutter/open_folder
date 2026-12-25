import 'package:pigeon/pigeon.dart';

// This file is where you define the interface between Dart code and host
// platform code. After editing this file, run
//   dart run pigeon --input pigeon/messages.dart
// to re-generate all of the output files.

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'open_folder',
    dartOut: 'lib/src/messages.g.dart',
    cppHeaderOut: 'windows/messages.g.h',
    cppSourceOut: 'windows/messages.g.cpp',
    cppOptions: CppOptions(namespace: 'open_folder'),
    gobjectHeaderOut: 'linux/messages.g.h',
    gobjectSourceOut: 'linux/messages.g.cc',
    kotlinOut:
        'android/src/main/kotlin/com/example/open_folder/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.example.open_folder'),
    swiftOut: [
      'ios/open_folder/Sources/open_folder/Messages.g.swift',
      'macos/open_folder/Sources/open_folder/Messages.g.swift',
    ],
  ),
)
enum ResultType {
  done,
  fileNotFound,
  error,
  noAppToOpen,
  permissionDenied,
}

class OpenFolderResult {
  final ResultType type;
  final String? message;

  OpenFolderResult({
    required this.type,
    this.message,
  });
}

@HostApi()
abstract class OpenFolderPluginApi {
  /// Returns the system version of the host platform.
  String getPlatformVersion();

  /// Opens the specified folder or the containing folder of a file.
  @async
  OpenFolderResult openFolder(String path);
}
