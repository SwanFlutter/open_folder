# open_folder

[![pub package](https://img.shields.io/pub/v/open_folder)](https://pub.dev/packages/open_folder)
[![Pub Points](https://img.shields.io/pub/points/open_folder)](https://pub.dev/packages/open_folder/score)
[![Pub Likes](https://img.shields.io/pub/likes/open_folder)](https://pub.dev/packages/open_folder/score)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://github.com/SwanFlutter/open_folder/blob/main/LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.3%2B-02569B.svg?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14%2B-0175C2.svg?logo=dart)](https://dart.dev)
[![GitHub issues](https://img.shields.io/github/issues/SwanFlutter/open_folder)](https://github.com/SwanFlutter/open_folder/issues)
[![GitHub forks](https://img.shields.io/github/forks/SwanFlutter/open_folder)](https://github.com/SwanFlutter/open_folder/network/members)
[![GitHub stars](https://img.shields.io/github/stars/SwanFlutter/open_folder)](https://github.com/SwanFlutter/open_folder/stargazers)
[![Flutter website](https://img.shields.io/badge/flutter-website-deepskyblue.svg)](https://docs.flutter.dev/packages-and-plugins/developing-packages)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-blue.svg)](https://pub.dev/packages/open_folder)

A Flutter plugin to open folders or reveal file locations in the system's default file manager on Android, iOS, macOS, Windows, and Linux.

Updated for modern Flutter (Pigeon type-safe Host API architecture).

---

## Features
- ✅ Full support for Android, iOS, macOS, Windows, and Linux
- ✅ Type-safe Pigeon host platform interface
- ✅ Opens directory paths directly in default system file manager
- ✅ **File Path Auto-Resolution**: When a file path is provided (e.g. `C:\path\to\document.pdf`), opens its containing folder and highlights/selects the file on supported platforms (Windows, macOS, Linux) or opens the containing folder (Android, iOS)
- ✅ Comprehensive result status (`done`, `fileNotFound`, `error`, `noAppToOpen`, `permissionDenied`)

---

## Installation

Add dependency to your `pubspec.yaml`:

```yaml
dependencies:
  open_folder: ^1.0.0
```

Then run:

```bash
flutter pub get
```

---

## Usage

### Import

```dart
import 'package:open_folder/open_folder.dart';
```

### Basic Example

```dart
final result = await OpenFolder.openFolder('/path/to/folder_or_file');

if (result.isSuccess) {
  print('Opened successfully: ${result.message}');
} else {
  print('Failed (${result.type.name}): ${result.message}');
}
```

---

## Platform Details

### Windows
- **Folders**: Opens Explorer inside the specified directory.
- **Files**: Opens Explorer and automatically selects/highlights the file inside its parent folder using `explorer.exe /select,"<filepath>"`.

### Android
- Resolves file paths to their containing directory.
- Opens the system file manager (DocumentsUI) through the storage root URI
  (`content://com.android.externalstorage.documents/root/primary`).

  **Why the root and not the folder itself:** DocumentsUI refuses `/document/…`
  and `/tree/…` URIs handed to it by another app — it throws
  `IllegalArgumentException: Invalid URI` from `DocumentsContract.getRootId()`
  (see `Metrics.sanitizeRoot`), and the activity crashes. The storage *root* URI is
  accepted on every Android version and OEM, so the file manager always opens on
  the shared storage where the requested folder is visible. The requested path is
  also passed as an extra (`path`, `folder`) for file managers that understand it.

### macOS
- **Folders**: Opens Finder inside the specified directory.
- **Files**: Highlights/selects the file inside Finder using `NSWorkspace.shared.selectFile(...)`.

### Linux
- **Folders**: Opens `xdg-open`, `nautilus`, `dolphin`, `thunar`, `pcmanfm`, or `caja`.
- **Files**: Highlights file in `nautilus` / `dolphin` or opens containing folder.

### iOS
- Resolves file paths to their containing directory.
- Opens the Files app (`shareddocuments://`) or presents folder location fallback.

---

## License
MIT License.
