package com.example.calc_vault

import android.content.pm.PackageManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import android.content.pm.ApplicationInfo
import android.util.Log

class MainActivity: FlutterActivity() {
    private val CHANNEL = "calcvault/apps"

    override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when(call.method) {
                "getInstalledApps" -> {
                    val apps = getInstalledApps()
                    result.success(apps)
                }
                "toggleApp" -> {
                    val packageName = call.argument<String>("packageName")!!
                    val hide = call.argument<Boolean>("hide")!!
                    toggleApp(packageName, hide)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun getInstalledApps(): List<Map<String, Any>> {
        val pm = packageManager
        val appsList = mutableListOf<Map<String, Any>>()
        val packages = pm.getInstalledApplications(PackageManager.GET_META_DATA)
        Log.d("HiddenMenuScreen", "Number of packages found: ${packages.size}")
        for (packageInfo in packages) {
            val isSystemApp = (packageInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0
            // Only include non-system apps by default, or you can adjust this logic
            if (!isSystemApp) {
                appsList.add(mapOf(
                    "name" to packageInfo.loadLabel(pm).toString(),
                    "package" to packageInfo.packageName,
                    "hidden" to !packageInfo.enabled
                ))
            }
        }
        return appsList
    }

    private fun toggleApp(packageName: String, hide: Boolean) {
        val pm = packageManager
        val newState = if (hide) PackageManager.COMPONENT_ENABLED_STATE_DISABLED else PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        pm.setApplicationEnabledSetting(packageName, newState, PackageManager.DONT_KILL_APP)
    }
}
