package com.minutelock.app

import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Process
import android.provider.Settings
import com.facebook.react.bridge.Arguments
import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.bridge.ReactContextBaseJavaModule
import com.facebook.react.bridge.ReactMethod

/**
 * Reference Android Native Module for MinuteLock.
 * Wire this into android/app/src/main/java/com/minutelock/app after running `npx expo prebuild`.
 */
class MinuteLockModule(private val reactContext: ReactApplicationContext) :
    ReactContextBaseJavaModule(reactContext) {

    override fun getName(): String = "MinuteLockModule"

    @ReactMethod
    fun getPermissionStatus(promise: Promise) {
        val map = Arguments.createMap()
        map.putBoolean("usageAccessGranted", hasUsageAccessPermission())
        map.putBoolean("overlayGranted", Settings.canDrawOverlays(reactContext))
        map.putBoolean("accessibilityEnabled", false) // Check AccessibilityManager against service component
        map.putBoolean("screenTimeAuthorized", false)
        promise.resolve(map)
    }

    @ReactMethod
    fun openUsageAccessSettings(promise: Promise) {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        reactContext.startActivity(intent)
        promise.resolve(null)
    }

    @ReactMethod
    fun openOverlaySettings(promise: Promise) {
        val intent = Intent(
            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            Uri.parse("package:${reactContext.packageName}")
        ).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        reactContext.startActivity(intent)
        promise.resolve(null)
    }

    @ReactMethod
    fun openAccessibilitySettings(promise: Promise) {
        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        reactContext.startActivity(intent)
        promise.resolve(null)
    }

    @ReactMethod
    fun syncRules(payloadJson: String, promise: Promise) {
        val prefs = reactContext.getSharedPreferences("minutelock_rules", Context.MODE_PRIVATE)
        prefs.edit().putString("rules_json", payloadJson).apply()
        promise.resolve(null)
    }

    private fun hasUsageAccessPermission(): Boolean {
        val appOps = reactContext.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.unsafeCheckOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            reactContext.packageName
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }
}
