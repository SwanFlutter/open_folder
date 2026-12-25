import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'open_folder_pigeon.dart';
import 'src/messages.g.dart';

export 'src/messages.g.dart' show OpenFolderResult, ResultType;

abstract class OpenFolderPlatform extends PlatformInterface {
  /// Constructs a OpenFolderPlatform.
  OpenFolderPlatform() : super(token: _token);

  static final Object _token = Object();

  static OpenFolderPlatform _instance = PigeonOpenFolder();

  /// The instance of [OpenFolderPlatform] to use.
  ///
  /// Defaults to [PigeonOpenFolder].
  static OpenFolderPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [OpenFolderPlatform] when
  /// they register themselves.
  static set instance(OpenFolderPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  Future<OpenFolderResult> openFolder(String path) {
    throw UnimplementedError('openFolder() has not been implemented.');
  }
}
