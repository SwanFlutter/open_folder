package com.example.open_folder

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.DocumentsContract
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.plugins.FlutterPlugin
import java.io.File

/** OpenFolderPlugin */
class OpenFolderPlugin : FlutterPlugin, OpenFolderPluginApi {

    private lateinit var context: Context

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        OpenFolderPluginApi.setUp(flutterPluginBinding.binaryMessenger, this)
    }

    override fun getPlatformVersion(): String = "Android ${Build.VERSION.RELEASE}"

    override suspend fun openFolder(path: String): OpenFolderResult {
        return try {
            val file = File(path)

            if (!file.exists()) {
                return OpenFolderResult(
                    type = ResultType.FILE_NOT_FOUND,
                    message = "Path does not exist: $path"
                )
            }

            val folder = if (file.isDirectory) file else (file.parentFile ?: file)
            if (!folder.isDirectory || !folder.exists()) {
                return OpenFolderResult(
                    type = ResultType.ERROR,
                    message = "Target directory does not exist or is invalid: ${folder.absolutePath}"
                )
            }

            // Method 1: Try DocumentsContract (Android 8+)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val docResult = tryOpenWithDocumentsContract(folder)
                if (docResult != null) return docResult
            }

            // Method 2: Try FileProvider
            val fpResult = tryOpenWithFileProvider(folder)
            if (fpResult != null) return fpResult

            // Method 3: Try specific file managers
            val fmResult = tryOpenWithSpecificFileManagers(folder)
            if (fmResult != null) return fmResult

            // Method 4: Generic intent
            val genericResult = tryOpenWithGenericIntent(folder)
            if (genericResult != null) return genericResult

            OpenFolderResult(
                type = ResultType.NO_APP_TO_OPEN,
                message = "No application available to open folders on this device"
            )

        } catch (e: Exception) {
            OpenFolderResult(
                type = ResultType.ERROR,
                message = "Failed to open folder: ${e.message}"
            )
        }
    }

    private fun tryOpenWithDocumentsContract(folder: File): OpenFolderResult? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return null

        return try {
            // Note: DocumentsUI rejects /document/ and /tree/ URIs handed to it
            // from outside (it throws "Invalid URI" from DocumentsContract
            // .getRootId), but it does accept the storage *root* URI and opens
            // the file manager at the top of the shared storage. That is the
            // most reliable way to bring the user to their files on every
            // Android version and OEM.
            val rootUri = Uri.parse(
                "content://com.android.externalstorage.documents/root/primary"
            )

            // The path is passed along as an extra too, so a file manager that
            // understands it (and the system DocumentsUI on newer releases)
            // can land on the requested folder. The URI itself has to stay the
            // storage root: DocumentsUI throws "Invalid URI" for /document/
            // and /tree/ URIs handed to it by another app.
            val targetPath = folder.absolutePath

            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(rootUri, DocumentsContract.Document.MIME_TYPE_DIR)
                putExtra("android.provider.extra.INITIAL_URI", rootUri)
                putExtra("path", targetPath)
                putExtra("folder", targetPath)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_ACTIVITY_CLEAR_TASK)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }

            context.startActivity(intent)
            OpenFolderResult(
                type = ResultType.DONE,
                message = "File manager opened (storage root) for: ${folder.absolutePath}"
            )
        } catch (e: Exception) {
            null
        }
    }

    private fun tryOpenWithFileProvider(folder: File): OpenFolderResult? {
        return try {
            val authority = "${context.packageName}.fileprovider"
            val uri = FileProvider.getUriForFile(context, authority, folder)

            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, DocumentsContract.Document.MIME_TYPE_DIR)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }

            context.startActivity(intent)
            OpenFolderResult(
                type = ResultType.DONE,
                message = "Folder opened with FileProvider: ${folder.absolutePath}"
            )
        } catch (e: Exception) {
            null
        }
    }

    private fun tryOpenWithSpecificFileManagers(folder: File): OpenFolderResult? {
        val fileManagers = listOf(
            "com.google.android.documentsui",
            "com.android.documentsui",
            "com.mi.android.globalFileexplorer",
            "com.estrongs.android.pop",
            "com.speedsoftware.explorer",
            "nextapp.fx",
            "com.ghisler.android.TotalCommander",
            "com.alphainventor.filemanager",
            "pl.solidexplorer2",
            "com.lonelycatgames.Xplore"
        )

        val externalStorageDir = android.os.Environment.getExternalStorageDirectory()
        val absolutePath = folder.absolutePath

        for (packageName in fileManagers) {
            try {
                val intent = when {
                    packageName.contains("documentsui") -> {
                        val relativePath = absolutePath.removePrefix(externalStorageDir.absolutePath)
                            .removePrefix("/")

                        val treeUri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                            DocumentsContract.buildDocumentUri(
                                "com.android.externalstorage.documents",
                                "primary:$relativePath"
                            )
                        } else {
                            Uri.fromFile(folder)
                        }

                        Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(treeUri, DocumentsContract.Document.MIME_TYPE_DIR)
                            setPackage(packageName)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                    }
                    else -> {
                        Intent(Intent.ACTION_VIEW).apply {
                            data = Uri.fromFile(folder)
                            setPackage(packageName)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                    }
                }

                context.startActivity(intent)
                return OpenFolderResult(
                    type = ResultType.DONE,
                    message = "Folder opened with $packageName: $absolutePath"
                )
            } catch (e: ActivityNotFoundException) {
                continue
            } catch (e: Exception) {
                continue
            }
        }

        return null
    }

    private fun tryOpenWithGenericIntent(folder: File): OpenFolderResult? {
        return try {
            val intent = Intent(Intent.ACTION_VIEW).apply {
                data = Uri.fromFile(folder)
                type = "resource/folder"
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addCategory(Intent.CATEGORY_DEFAULT)
            }

            val packageManager = context.packageManager
            val activities = packageManager.queryIntentActivities(intent, 0)

            if (activities.isNotEmpty()) {
                context.startActivity(intent)
                return OpenFolderResult(
                    type = ResultType.DONE,
                    message = "Folder opened: ${folder.absolutePath}"
                )
            }

            null
        } catch (e: Exception) {
            null
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        OpenFolderPluginApi.setUp(binding.binaryMessenger, null)
    }
}
