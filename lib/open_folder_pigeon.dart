import 'package:flutter/foundation.dart';

import 'open_folder_platform_interface.dart';
import 'src/messages.g.dart';

/// An implementation of [OpenFolderPlatform] that uses Pigeon, for
/// non-web platforms.
class PigeonOpenFolder extends OpenFolderPlatform {
  /// Creates a new plugin implementation instance.
  PigeonOpenFolder({@visibleForTesting OpenFolderPluginApi? api})
    : _hostApi = api ?? OpenFolderPluginApi();

  final OpenFolderPluginApi _hostApi;

  @override
  Future<String?> getPlatformVersion() async {
    return _hostApi.getPlatformVersion();
  }

  @override
  Future<OpenFolderResult> openFolder(String path) async {
    return _hostApi.openFolder(path);
  }
}
