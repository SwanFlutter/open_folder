import 'package:flutter_test/flutter_test.dart';
import 'package:open_folder/open_folder.dart';
import 'package:open_folder/open_folder_pigeon.dart';
import 'package:open_folder/open_folder_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockOpenFolderPlatform
    with MockPlatformInterfaceMixin
    implements OpenFolderPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<OpenFolderResult> openFolder(String path) =>
      Future.value(OpenFolderResult(type: ResultType.done, message: 'Opened'));
}

void main() {
  final initialPlatform = OpenFolderPlatform.instance;

  test('PigeonOpenFolder is the default instance', () {
    expect(initialPlatform, isInstanceOf<PigeonOpenFolder>());
  });

  test('getPlatformVersion', () async {
    OpenFolder openFolderPlugin = OpenFolder();
    MockOpenFolderPlatform fakePlatform = MockOpenFolderPlatform();
    OpenFolderPlatform.instance = fakePlatform;

    expect(await openFolderPlugin.getPlatformVersion(), '42');
  });

  test('openFolder', () async {
    MockOpenFolderPlatform fakePlatform = MockOpenFolderPlatform();
    OpenFolderPlatform.instance = fakePlatform;

    final result = await OpenFolder.openFolder('/test/path');
    expect(result.type, ResultType.done);
    expect(result.isSuccess, isTrue);
    expect(result.message, 'Opened');
  });
}
