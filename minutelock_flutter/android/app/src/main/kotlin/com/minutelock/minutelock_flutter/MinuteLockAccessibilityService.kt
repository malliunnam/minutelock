package com.minutelock.minutelock_flutter

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import org.json.JSONObject
import java.util.Calendar

/**
 * Monitors foreground window transitions on Android and brings MinuteLock's
 * unbreakable lock shield to the front whenever a locked app is opened.
 */
class MinuteLockAccessibilityService : AccessibilityService() {

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event?.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        val pkg = event.packageName?.toString() ?: return
        if (pkg == packageName || pkg == "com.android.systemui") return

        if (isPackageCurrentlyLocked(pkg)) {
            val intent = Intent(this, MainActivity::class.java).apply {
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP
                )
                putExtra("blockedPackage", pkg)
            }
            startActivity(intent)
        }
    }

    override fun onInterrupt() {}

    private fun isPackageCurrentlyLocked(targetPackage: String): Boolean {
        // Phone calls and text messages (SMS) are always allowed in every mode.
        if (isAlwaysAllowedCommunicationPackage(targetPackage)) {
            return false
        }

        val raw = getSharedPreferences("minutelock_rules", Context.MODE_PRIVATE)
            .getString("rules_json", null) ?: return false

        return try {
            val root = JSONObject(raw)
            val apps = root.optJSONArray("apps") ?: return false
            val groups = root.optJSONArray("groups") ?: return false
            val schedules = root.optJSONArray("schedules")
            val lockMap = root.optJSONObject("appLockUntilMs")
            val quickFocusEndsAtMs = root.optLong("quickFocusEndsAtMs", 0L)
            val zenEndsAtMs = root.optLong("zenEndsAtMs", 0L)
            val nowMs = System.currentTimeMillis()

            // During OxygenOS-style Zen Space, block all non-communication apps at OS level.
            if (zenEndsAtMs > nowMs) {
                return true
            }

            var matchedAppId: String? = null
            var matchedGroupId: String? = null
            for (i in 0 until apps.length()) {
                val app = apps.getJSONObject(i)
                if (app.optBoolean("isSelected", false) &&
                    app.optString("packageNameAndroid") == targetPackage
                ) {
                    matchedAppId = app.optString("id")
                    matchedGroupId = app.optString("groupId")
                    break
                }
            }
            if (matchedAppId == null) return false

            if (lockMap != null && lockMap.optLong(matchedAppId, 0L) > nowMs) {
                return true
            }
            if (quickFocusEndsAtMs > nowMs) {
                return true
            }

            if (schedules != null && isAnyScheduleActive(schedules)) {
                return true
            }

            var groupLimitSeconds = 0
            for (i in 0 until groups.length()) {
                val g = groups.getJSONObject(i)
                if (g.optString("id") == matchedGroupId) {
                    groupLimitSeconds = g.optInt("dailyLimitMinutes", 0) * 60
                    break
                }
            }
            if (groupLimitSeconds > 0) {
                var usedSeconds = 0
                for (i in 0 until apps.length()) {
                    val app = apps.getJSONObject(i)
                    if (app.optBoolean("isSelected", false) &&
                        app.optString("groupId") == matchedGroupId
                    ) {
                        usedSeconds += app.optInt("usedMinutesToday", 0) * 60 +
                            app.optInt("usedSecondsRemainder", 0)
                    }
                }
                if (usedSeconds >= groupLimitSeconds) {
                    return true
                }
            }
            false
        } catch (_: Exception) {
            false
        }
    }

    private fun isAnyScheduleActive(schedules: org.json.JSONArray): Boolean {
        val cal = Calendar.getInstance()
        val day = cal.get(Calendar.DAY_OF_WEEK) - 1 // 0 = Sun .. 6 = Sat
        val prevDay = (day + 6) % 7
        val currentMinutes = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)

        for (i in 0 until schedules.length()) {
            val s = schedules.getJSONObject(i)
            if (!s.optBoolean("enabled", false)) continue
            val startMin = s.optInt("startHour") * 60 + s.optInt("startMinute")
            val endMin = s.optInt("endHour") * 60 + s.optInt("endMinute")
            val days = s.optJSONArray("daysOfWeek") ?: continue

            fun containsDay(target: Int): Boolean {
                for (d in 0 until days.length()) {
                    if (days.optInt(d) == target) return true
                }
                return false
            }

            val active = if (startMin <= endMin) {
                containsDay(day) && currentMinutes in startMin until endMin
            } else {
                (containsDay(day) && currentMinutes >= startMin) ||
                    (containsDay(prevDay) && currentMinutes < endMin)
            }
            if (active) return true
        }
        return false
    }

    private fun isAlwaysAllowedCommunicationPackage(pkg: String): Boolean {
        val p = pkg.lowercase()
        return p == "com.google.android.dialer" ||
            p == "com.android.dialer" ||
            p == "com.samsung.android.dialer" ||
            p == "com.oneplus.dialer" ||
            p == "com.android.incallui" ||
            p == "com.samsung.android.incallui" ||
            p == "com.android.server.telecom" ||
            p.endsWith(".dialer") ||
            p == "com.google.android.apps.messaging" ||
            p == "com.android.mms" ||
            p == "com.samsung.android.messaging" ||
            p == "com.oneplus.mms" ||
            p.endsWith(".mms") ||
            p == "com.android.messaging"
    }
}
