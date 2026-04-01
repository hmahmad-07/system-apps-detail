
package com.example.installed_apps_detail

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import android.provider.Settings

class MainActivity : FlutterActivity() {
    
    private val CHANNEL = "app_info_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            val packageName = call.arguments<String>() ?: ""
            when (call.method) {
                "getAppAdditionalInfo" -> {
                    val appInfo = getAppAdditionalInfo(packageName)
                    if (appInfo != null) {
                        result.success(appInfo)
                    } else {
                        result.error("UNAVAILABLE", "App info not available.", null)
                    }
                }
                "openAppSettings" -> openAppSettings(packageName, result)
                "uninstallApp" -> uninstallApp(packageName, result)
                else -> result.notImplemented()
            }
        }
    }


    private fun getAppAdditionalInfo(packageName: String): Map<String, Any?>? {
        return try {
            val pm = applicationContext.packageManager
            val packageInfo = pm.getPackageInfo(packageName, PackageManager.GET_PERMISSIONS or PackageManager.GET_META_DATA)
            val appInfo = pm.getApplicationInfo(packageName, 0)
    
            val apkSizeBytes = File(appInfo.sourceDir).length()
            val apkSizeMB = apkSizeBytes / (1024.0 * 1024.0)
    
            val targetSdk = appInfo.targetSdkVersion
            val minSdk = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) appInfo.minSdkVersion else "N/A"
    
            val dateFormat = SimpleDateFormat("MMM dd, yyyy", Locale.getDefault())
            val installDate = dateFormat.format(Date(packageInfo.firstInstallTime))
            val updateDate = dateFormat.format(Date(packageInfo.lastUpdateTime))
    
            val dataPath = appInfo.dataDir
            val apkPath = appInfo.sourceDir
    
            val installerPackageName = pm.getInstallerPackageName(packageName)
            val installer = when (installerPackageName) {
                "com.android.vending" -> "Play Store"
                "com.google.android.packageinstaller" -> "App Store"
                else -> "Unknown"
            }
    
            val requestedPermissions = packageInfo.requestedPermissions ?: arrayOf()
            val permissionsList = requestedPermissions.toList()
    
            mapOf(
                "ApkSizeMB" to "%.2f MB".format(apkSizeMB),
                "TargetSdk" to targetSdk,
                "MinSdk" to minSdk,
                "InstallDate" to installDate,
                "UpdateDate" to updateDate,
                "DataPath" to dataPath,
                "ApkPath" to apkPath,
                "Installer" to installer,
                "permissions" to permissionsList
            )
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }
    

    private fun openAppSettings(packageName: String, result: MethodChannel.Result) {
        try {
            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
            result.success("App settings opened successfully.")
        } catch (e: Exception) {
            result.error("ERROR", "Failed to open app settings: ${e.message}", null)
        }
    }

    private fun uninstallApp(packageName: String, result: MethodChannel.Result) {
        try {
            val intent = Intent(Intent.ACTION_UNINSTALL_PACKAGE)
            intent.data = Uri.parse("package:$packageName")
            intent.putExtra(Intent.EXTRA_RETURN_RESULT, true)
            startActivity(intent)  
            result.success("Uninstallation initiated")
        } catch (e: Exception) {
            e.printStackTrace()
            result.error("ERROR", "Failed to initiate uninstallation: ${e.message}", null)
        }
    }
}
