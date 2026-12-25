import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_folder/open_folder_pigeon.dart';
import 'package:open_folder/src/messages.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('getPlatformVersion', () async {
    final api = FakeOpenFolderPluginApi(platformVersion: '42');
    final plugin = PigeonOpenFolder(api: api);

    expect(await plugin.getPlatformVersion(), '42');
  });

  test('openFolder', () async {
    final api = FakeOpenFolderPluginApi(platformVersion: '42');
    final plugin = PigeonOpenFolder(api: api);

    final result = await plugin.openFolder('/path/to/folder');
    expect(result.type, ResultType.done);
    expect(result.message, 'Opened');
  });
}

/// Fake implementation of the Pigeon API that provides a pre-set response.
class FakeOpenFolderPluginApi implements OpenFolderPluginApi {
  FakeOpenFolderPluginApi({required this.platformVersion});

  final String platformVersion;

  @override
  Future<String> getPlatformVersion() async {
    return platformVersion;
  }

  @override
  Future<OpenFolderResult> openFolder(String path) async {
    return OpenFolderResult(type: ResultType.done, message: 'Opened');
  }

  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}
