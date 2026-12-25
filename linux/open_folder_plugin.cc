#include "include/open_folder/open_folder_plugin.h"

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <sys/utsname.h>
#include <glib.h>
#include <gio/gio.h>
#include <sys/stat.h>
#include <unistd.h>

#include <cstring>

#include "messages.g.h"
#include "open_folder_plugin_private.h"

#define OPEN_FOLDER_PLUGIN(obj) \
  (G_TYPE_CHECK_INSTANCE_CAST((obj), open_folder_plugin_get_type(), \
                              OpenFolderPlugin))

struct _OpenFolderPlugin {
  GObject parent_instance;
};

G_DEFINE_TYPE(OpenFolderPlugin, open_folder_plugin, g_object_get_type())

gchar* open_folder_plugin_get_platform_version() {
  struct utsname uname_data = {};
  uname(&uname_data);
  return g_strdup_printf("Linux %s", uname_data.version);
}

static OpenFolderOpenFolderPluginApiGetPlatformVersionResponse *handle_get_platform_version(gpointer user_data) {
  g_autofree gchar *version = open_folder_plugin_get_platform_version();
  return open_folder_open_folder_plugin_api_get_platform_version_response_new(version);
}

static void handle_open_folder(const gchar* path, OpenFolderOpenFolderPluginApiResponseHandle* response_handle, gpointer user_data) {
  if (path == nullptr || strlen(path) == 0) {
    g_autoptr(OpenFolderOpenFolderResult) res = open_folder_open_folder_result_new(
        OPEN_FOLDER_RESULT_TYPE_ERROR, "Path is required");
    open_folder_open_folder_plugin_api_respond_open_folder(response_handle, res);
    return;
  }

  struct stat st;
  if (stat(path, &st) != 0) {
    g_autofree gchar* msg = g_strdup_printf("Path does not exist: %s", path);
    g_autoptr(OpenFolderOpenFolderResult) res = open_folder_open_folder_result_new(
        OPEN_FOLDER_RESULT_TYPE_FILE_NOT_FOUND, msg);
    open_folder_open_folder_plugin_api_respond_open_folder(response_handle, res);
    return;
  }

  gboolean is_dir = S_ISDIR(st.st_mode);
  g_autofree gchar* target_dir = is_dir ? g_strdup(path) : g_path_get_dirname(path);

  gboolean success = FALSE;

  if (!is_dir) {
    // If it's a file, try file managers supporting file selection first
    const gchar* select_file_managers[] = {
      "nautilus --select",
      "dolphin --select",
      nullptr
    };
    for (int i = 0; select_file_managers[i] != nullptr && !success; i++) {
      g_autofree gchar* cmd = g_strdup_printf("%s \"%s\"", select_file_managers[i], path);
      if (system(cmd) == 0) {
        success = TRUE;
      }
    }
  }

  if (!success) {
    const gchar* commands[] = {
      "xdg-open",
      "nautilus",
      "dolphin",
      "thunar",
      "pcmanfm",
      "caja",
      nullptr
    };

    for (int i = 0; commands[i] != nullptr && !success; i++) {
      g_autofree gchar* which_cmd = g_strdup_printf("which %s > /dev/null 2>&1", commands[i]);
      if (system(which_cmd) == 0) {
        g_autofree gchar* cmd = g_strdup_printf("%s \"%s\"", commands[i], target_dir);
        if (system(cmd) == 0) {
          success = TRUE;
        }
      }
    }
  }

  if (success) {
    g_autofree gchar* msg = is_dir ? g_strdup("Folder opened") : g_strdup("Containing folder opened");
    g_autoptr(OpenFolderOpenFolderResult) res = open_folder_open_folder_result_new(
        OPEN_FOLDER_RESULT_TYPE_DONE, msg);
    open_folder_open_folder_plugin_api_respond_open_folder(response_handle, res);
  } else {
    g_autoptr(OpenFolderOpenFolderResult) res = open_folder_open_folder_result_new(
        OPEN_FOLDER_RESULT_TYPE_NO_APP_TO_OPEN, "Failed to open folder - no suitable file manager found");
    open_folder_open_folder_plugin_api_respond_open_folder(response_handle, res);
  }
}

static void open_folder_plugin_dispose(GObject* object) {
  G_OBJECT_CLASS(open_folder_plugin_parent_class)->dispose(object);
}

static void open_folder_plugin_class_init(OpenFolderPluginClass* klass) {
  G_OBJECT_CLASS(klass)->dispose = open_folder_plugin_dispose;
}

static void open_folder_plugin_init(OpenFolderPlugin* self) {}

void open_folder_plugin_register_with_registrar(FlPluginRegistrar* registrar) {
  OpenFolderPlugin* plugin = OPEN_FOLDER_PLUGIN(
      g_object_new(open_folder_plugin_get_type(), nullptr));

  static OpenFolderOpenFolderPluginApiVTable api_vtable = {
    .get_platform_version = handle_get_platform_version,
    .open_folder = handle_open_folder
  };
  open_folder_open_folder_plugin_api_set_method_handlers(
    fl_plugin_registrar_get_messenger(registrar), nullptr,
    &api_vtable, g_object_ref(plugin), g_object_unref);

  g_object_unref(plugin);
}
