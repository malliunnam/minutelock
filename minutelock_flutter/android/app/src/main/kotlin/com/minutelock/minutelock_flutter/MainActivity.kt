package com.minutelock.minutelock_flutter

import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private val channelName = "com.minutelock/blocker"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getPermissionStatus" -> {
                        result.success(
                            mapOf(
                                "usageAccessGranted" to hasUsageAccessPermission(),
                                "overlayGranted" to Settings.canDrawOverlays(this),
                                "accessibilityEnabled" to isAccessibilityServiceEnabled(),
                                "screenTimeAuthorized" to false,
                                "isDefaultLauncher" to isDefaultHomeLauncher(),
                            )
                        )
                    }

                    "getInstalledApps" -> {
                        result.success(queryInstalledLaunchableApps())
                    }

                    "launchApp" -> {
                        val pkg = call.argument<String>("packageName")
                        if (pkg.isNullOrBlank()) {
                            result.success(false)
                        } else {
                            val launchIntent = packageManager.getLaunchIntentForPackage(pkg)
                            if (launchIntent != null) {
                                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                startActivity(launchIntent)
                                result.success(true)
                            } else {
                                result.success(false)
                            }
                        }
                    }

                    "openDefaultLauncherSettings" -> {
                        startActivity(
                            Intent(Settings.ACTION_HOME_SETTINGS).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                        )
                        result.success(null)
                    }

                    "openUsageAccessSettings" -> {
                        startActivity(
                            Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                        )
                        result.success(null)
                    }

                    "openOverlaySettings" -> {
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            ).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                        )
                        result.success(null)
                    }

                    "openAccessibilitySettings" -> {
                        startActivity(
                            Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                        )
                        result.success(null)
                    }

                    "syncRules" -> {
                        val payloadJson = call.argument<String>("payloadJson") ?: "{}"
                        getSharedPreferences("minutelock_rules", Context.MODE_PRIVATE)
                            .edit()
                            .putString("rules_json", payloadJson)
                            .apply()
                        result.success(null)
                    }

                    "loadRules" -> {
                        val saved = getSharedPreferences("minutelock_rules", Context.MODE_PRIVATE)
                            .getString("rules_json", null)
                        result.success(saved)
                    }

                    "getTodayUsageSeconds" -> {
                        val pkgs = call.argument<List<String>>("packageNames") ?: emptyList()
                        val sinceMs = call.argument<Number>("sinceEpochMs")?.toLong()
                            ?: (System.currentTimeMillis() - 86_400_000L)
                        result.success(queryTodayUsageSeconds(pkgs, sinceMs))
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun queryInstalledLaunchableApps(): List<Map<String, Any>> {
        val intent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val resolved = packageManager.queryIntentActivities(intent, PackageManager.MATCH_ALL)
        val seen = HashSet<String>()
        val list = mutableListOf<Map<String, Any>>()
        for (info in resolved) {
            val pkg = info.activityInfo?.packageName ?: continue
            if (pkg == packageName || !seen.add(pkg)) continue
            val label = info.loadLabel(packageManager)?.toString() ?: pkg
            val entry = mutableMapOf<String, Any>(
                "name" to label,
                "packageName" to pkg,
            )
            val iconBytes = try {
                drawableToPngBytes(info.loadIcon(packageManager))
            } catch (_: Exception) {
                null
            }
            if (iconBytes != null) {
                entry["iconBytes"] = iconBytes
            }
            list.add(entry)
        }
        list.sortBy { (it["name"] as? String)?.lowercase() ?: "" }
        return list
    }

    private fun drawableToPngBytes(drawable: Drawable): ByteArray {
        val targetSize = 96
        val rawBitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            drawable.bitmap
        } else {
            val bmp = Bitmap.createBitmap(targetSize, targetSize, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bmp)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            bmp
        }
        val scaled = if (rawBitmap.width != targetSize || rawBitmap.height != targetSize) {
            Bitmap.createScaledBitmap(rawBitmap, targetSize, targetSize, true)
        } else {
            rawBitmap
        }
        val out = ByteArrayOutputStream()
        scaled.compress(Bitmap.CompressFormat.PNG, 90, out)
        return out.toByteArray()
    }

    private fun queryTodayUsageSeconds(
        targetPackages: List<String>,
        sinceEpochMs: Long,
    ): Map<String, Int> {
        if (!hasUsageAccessPermission() || targetPackages.isEmpty()) {
            return emptyMap()
        }
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val now = System.currentTimeMillis()
        val stats = usm.queryAndAggregateUsageStats(sinceEpochMs, now)
        val out = mutableMapOf<String, Int>()
        for (pkg in targetPackages) {
            val totalMs = stats[pkg]?.totalTimeInForeground ?: 0L
            out[pkg] = (totalMs / 1000L).toInt().coerceAtLeast(0)
        }
        return out
    }

    private fun isDefaultHomeLauncher(): Boolean {
        val intent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
        }
        val resolved = packageManager.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY)
        return resolved?.activityInfo?.packageName == packageName
    }

    private fun hasUsageAccessPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.unsafeCheckOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            packageName
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val expectedComponent = "$packageName/${MinuteLockAccessibilityService::class.java.name}"
        val enabled = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false
        return enabled.split(':').any { it.equals(expectedComponent, ignoreCase = true) }
    }
}
