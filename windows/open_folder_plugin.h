#ifndef FLUTTER_PLUGIN_OPEN_FOLDER_PLUGIN_H_
#define FLUTTER_PLUGIN_OPEN_FOLDER_PLUGIN_H_

#include <flutter/plugin_registrar_windows.h>

#include <functional>
#include <memory>
#include <string>

#include "messages.g.h"

namespace open_folder {

class OpenFolderPlugin : public flutter::Plugin, public OpenFolderPluginApi {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  OpenFolderPlugin();

  virtual ~OpenFolderPlugin();

  // Disallow copy and assign.
  OpenFolderPlugin(const OpenFolderPlugin&) = delete;
  OpenFolderPlugin& operator=(const OpenFolderPlugin&) = delete;

  ErrorOr<std::string> GetPlatformVersion() override;
  void OpenFolder(
      const std::string& path,
      std::function<void(ErrorOr<OpenFolderResult> reply)> result) override;
};

}  // namespace open_folder

#endif  // FLUTTER_PLUGIN_OPEN_FOLDER_PLUGIN_H_
