package com.schmiemandev.dvfa

import android.content.Context
import android.os.Build
import android.provider.Settings
import java.io.File

object SecurityChecks {
    const val CHANNEL = "com.schmiemandev.dvfa/security"

    private val SU_PATHS = arrayOf(
        "/system/bin/su",
        "/system/xbin/su",
        "/system/sbin/su",
        "/sbin/su",
        "/vendor/bin/su",
        "/su/bin/su",
        "/data/local/su",
        "/data/local/bin/su",
        "/data/local/xbin/su",
        "/system/app/Superuser.apk",
        "/system/app/SuperSU.apk",
    )

    fun isDeviceCompromised(context: Context): Boolean {
        return isDeviceRooted() || isUsbDebuggingEnabled(context) || isEmulator()
    }

    fun isDeviceRooted(): Boolean {
        return hasTestKeys() || hasSuBinary() || canExecuteSu()
    }

    fun isUsbDebuggingEnabled(context: Context): Boolean {
        return Settings.Global.getInt(context.contentResolver, Settings.Global.ADB_ENABLED, 0) == 1
    }

    fun isEmulator(): Boolean {
        return Build.FINGERPRINT.startsWith("generic") ||
            Build.FINGERPRINT.contains("emulator") ||
            Build.FINGERPRINT.contains("sdk_gphone") ||
            Build.HARDWARE == "goldfish" ||
            Build.HARDWARE == "ranchu" ||
            Build.PRODUCT.contains("sdk")
    }

    fun hasTestKeys(): Boolean {
        return Build.TAGS?.contains("test-keys") == true
    }

    fun hasSuBinary(): Boolean {
        return SU_PATHS.any { File(it).exists() }
    }

    fun canExecuteSu(): Boolean {
        var process: Process? = null
        return try {
            process = Runtime.getRuntime().exec(arrayOf("which", "su"))
            process.inputStream.bufferedReader().readLine() != null
        } catch (e: Exception) {
            false
        } finally {
            process?.destroy()
        }
    }
}
