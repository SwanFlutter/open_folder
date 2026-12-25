## 1.0.0

- First stable release of `open_folder`.
- Supports opening folders and revealing file locations on Android, iOS,
  macOS, Windows, and Linux.
- Provides a typed Pigeon host API and structured operation results.

---

## 0.0.4

- Updates minimum supported SDK version to Flutter 3.44 / Dart 3.12.
- Migrates Android plugin to built-in Kotlin (removes legacy KGP apply).
- Fixes Windows: use `CreateProcess` instead of `system()` to avoid false
  "Exit code 1" errors when Explorer delegates to a running instance.

---

## 0.0.3

* Fix bug android path

---

## 0.0.2

* Fix Bug: Handle null folder path gracefully.

---

## 0.0.1

* Initial release of the open_folder plugin.

