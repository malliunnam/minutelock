package com.minutelock.minutelock_flutter

import android.annotation.SuppressLint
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
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterActivityLaunchConfigs
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "com.minutelock/blocker"
    private val bgExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var methodChannel: MethodChannel? = null

    override fun getBackgroundMode(): FlutterActivityLaunchConfigs.BackgroundMode {
        return FlutterActivityLaunchConfigs.BackgroundMode.transparent
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        WindowCompat.setDecorFitsSystemWindows(window, false)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (intent.hasCategory(Intent.CATEGORY_HOME) || intent.action == Intent.ACTION_MAIN) {
            methodChannel?.invokeMethod("onHomePressed", null)
        }
    }

    override fun onDestroy() {
        bgExecutor.shutdownNow()
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        methodChannel = channel
        channel.setMethodCallHandler { call, result ->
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
                    bgExecutor.execute {
                        val apps = queryInstalledLaunchableApps()
                        mainHandler.post { result.success(apps) }
                    }
                }

                "getSystemRolePackages" -> {
                    bgExecutor.execute {
                        val roles = resolveDefaultSystemRolePackages()
                        mainHandler.post { result.success(roles) }
                    }
                }

                "launchApp" -> {
                    val pkg = call.argument<String>("packageName")
                    if (pkg.isNullOrBlank()) {
                        result.success(false)
                    } else {
                        val launchIntent = packageManager.getLaunchIntentForPackage(pkg)
                        if (launchIntent != null) {
                            launchIntent.addFlags(
                                Intent.FLAG_ACTIVITY_NEW_TASK or
                                    Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
                            )
                            startActivity(launchIntent)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                }

                "openAppInfo" -> {
                    val pkg = call.argument<String>("packageName")
                    if (!pkg.isNullOrBlank()) {
                        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                            data = Uri.parse("package:$pkg")
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }

                "uninstallApp" -> {
                    val pkg = call.argument<String>("packageName")
                    if (!pkg.isNullOrBlank()) {
                        val intent = Intent(Intent.ACTION_DELETE).apply {
                            data = Uri.parse("package:$pkg")
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }

                "expandNotifications" -> {
                    result.success(tryExpandNotificationShade())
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
                    bgExecutor.execute {
                        val saved = getSharedPreferences("minutelock_rules", Context.MODE_PRIVATE)
                            .getString("rules_json", null)
                        mainHandler.post { result.success(saved) }
                    }
                }

                "getTodayUsageSeconds" -> {
                    val pkgs = call.argument<List<String>>("packageNames") ?: emptyList()
                    val sinceMs = call.argument<Number>("sinceEpochMs")?.toLong()
                        ?: (System.currentTimeMillis() - 86_400_000L)
                    bgExecutor.execute {
                        val stats = queryTodayUsageSeconds(pkgs, sinceMs)
                        mainHandler.post { result.success(stats) }
                    }
                }

                "expandNotifications" -> {
                    result.success(tryExpandNotificationShade())
                }

                else -> result.notImplemented()
            }
        }
    }

    @SuppressLint("WrongConstant", "PrivateApi")
    private fun tryExpandNotificationShade(): Boolean {
        return try {
            val sbService = getSystemService("statusbar") ?: return false
            val statusbarManager = Class.forName("android.app.StatusBarManager")
            val expand = statusbarManager.getMethod("expandNotificationsPanel")
            expand.invoke(sbService)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun resolveDefaultSystemRolePackages(): Map<String, String> {
        val roles = mutableMapOf<String, String>()
        resolveLaunchablePackageForIntent(Intent(Intent.ACTION_DIAL))?.let {
            roles["phone"] = it
        }
        resolveLaunchablePackageForIntent(
            Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:"))
        )?.let {
            roles["messages"] = it
        }
        resolveLaunchablePackageForIntent(Intent(MediaStore.ACTION_IMAGE_CAPTURE))?.let {
            roles["camera"] = it
        }
        resolveLaunchablePackageForIntent(
            Intent(Intent.ACTION_VIEW, Uri.parse("https://example.com"))
        )?.let {
            roles["browser"] = it
        }
        return roles
    }

    private fun resolveLaunchablePackageForIntent(intent: Intent): String? {
        return try {
            val resolved = packageManager.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY)
            val pkg = resolved?.activityInfo?.packageName ?: return null
            if (pkg == "android" || packageManager.getLaunchIntentForPackage(pkg) == null) {
                val candidates = packageManager.queryIntentActivities(intent, PackageManager.MATCH_ALL)
                candidates.firstOrNull {
                    val cp = it.activityInfo?.packageName
                    cp != null && cp != "android" && packageManager.getLaunchIntentForPackage(cp) != null
                }?.activityInfo?.packageName
            } else {
                pkg
            }
        } catch (_: Exception) {
            null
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
                drawableToWebpBytes(info.loadIcon(packageManager))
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

    private fun drawableToWebpBytes(drawable: Drawable): ByteArray {
        val targetSize = 72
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
        val out = ByteArrayOutputStream(2048)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            scaled.compress(Bitmap.CompressFormat.WEBP_LOSSY, 76, out)
        } else {
            @Suppress("DEPRECATION")
            scaled.compress(Bitmap.CompressFormat.WEBP, 76, out)
        }
        if (scaled !== rawBitmap) {
            scaled.recycle()
        }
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
