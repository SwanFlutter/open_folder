#include "open_folder_plugin.h"

// This must be included before many other Windows headers.
#include <windows.h>
#include <shellapi.h>

// For getPlatformVersion; remove unless needed for your plugin implementation.
#include <VersionHelpers.h>

#include <flutter/plugin_registrar_windows.h>

#include <algorithm>
#include <memory>
#include <sstream>
#include <string>

#include "messages.g.h"

namespace open_folder {

// static
void OpenFolderPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows *registrar) {
  auto plugin = std::make_unique<OpenFolderPlugin>();
  OpenFolderPluginApi::SetUp(registrar->messenger(), plugin.get());
  registrar->AddPlugin(std::move(plugin));
}

OpenFolderPlugin::OpenFolderPlugin() {}

OpenFolderPlugin::~OpenFolderPlugin() {}

ErrorOr<std::string> OpenFolderPlugin::GetPlatformVersion() {
  std::ostringstream version_stream;
  version_stream << "Windows ";
  if (IsWindows10OrGreater()) {
    version_stream << "10+";
  } else if (IsWindows8OrGreater()) {
    version_stream << "8";
  } else if (IsWindows7OrGreater()) {
    version_stream << "7";
  }
  return version_stream.str();
}

void OpenFolderPlugin::OpenFolder(
    const std::string& path,
    std::function<void(ErrorOr<OpenFolderResult> reply)> result) {

  if (path.empty()) {
    std::string msg = "Path is required";
    result(OpenFolderResult(ResultType::kError, &msg));
    return;
  }

  // Convert UTF-8 path to wide string
  auto utf8_to_wide = [](const std::string& utf8) -> std::wstring {
    if (utf8.empty()) return {};
    int len = MultiByteToWideChar(CP_UTF8, 0, utf8.c_str(), -1, nullptr, 0);
    std::wstring wide(len, 0);
    MultiByteToWideChar(CP_UTF8, 0, utf8.c_str(), -1, wide.data(), len);
    if (!wide.empty() && wide.back() == L'\0') {
      wide.pop_back();
    }
    return wide;
  };

  std::wstring wide_path = utf8_to_wide(path);

  // Normalize slashes to backslashes
  std::replace(wide_path.begin(), wide_path.end(), L'/', L'\\');

  // Check if target file/folder exists
  DWORD attrs = GetFileAttributesW(wide_path.c_str());
  if (attrs == INVALID_FILE_ATTRIBUTES) {
    std::string msg = "Path does not exist: " + path;
    result(OpenFolderResult(ResultType::kFileNotFound, &msg));
    return;
  }

  bool is_directory = (attrs & FILE_ATTRIBUTE_DIRECTORY) != 0;

  std::wstring cmd;
  if (is_directory) {
    // For directories, open the directory directly in Explorer
    cmd = L"explorer.exe \"" + wide_path + L"\"";
  } else {
    // For files, open Explorer and select/highlight the file inside its parent folder
    cmd = L"explorer.exe /select,\"" + wide_path + L"\"";
  }

  STARTUPINFOW si = {};
  si.cb = sizeof(si);
  PROCESS_INFORMATION pi = {};

  BOOL launched = CreateProcessW(
    nullptr,
    cmd.data(),
    nullptr, nullptr,
    FALSE,
    0,
    nullptr, nullptr,
    &si, &pi
  );

  if (launched) {
    CloseHandle(pi.hProcess);
    CloseHandle(pi.hThread);
    std::string msg = is_directory ? "Folder opened in Explorer" : "File selected in Explorer";
    result(OpenFolderResult(ResultType::kDone, &msg));
  } else {
    // Fallback using ShellExecuteW
    HINSTANCE hr;
    if (is_directory) {
      hr = ShellExecuteW(nullptr, L"explore", wide_path.c_str(), nullptr, nullptr, SW_SHOWNORMAL);
    } else {
      hr = ShellExecuteW(nullptr, L"open", wide_path.c_str(), nullptr, nullptr, SW_SHOWNORMAL);
    }
    if (reinterpret_cast<intptr_t>(hr) > 32) {
      std::string msg = "Opened in Explorer via ShellExecute";
      result(OpenFolderResult(ResultType::kDone, &msg));
    } else {
      std::string msg = "Failed to open in Explorer: Error code " + std::to_string(GetLastError());
      result(OpenFolderResult(ResultType::kError, &msg));
    }
  }
}

}  // namespace open_folder
