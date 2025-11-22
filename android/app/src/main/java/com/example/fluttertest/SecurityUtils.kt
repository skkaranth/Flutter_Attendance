package com.example.fluttertest

import android.content.Context
import android.location.LocationManager
import android.os.Build
import android.provider.Settings
import java.io.File
import java.net.NetworkInterface

object SecurityUtils {

    /** ✅ Detect Developer Options enabled */
    fun isDeveloperOptionsEnabled(context: Context): Boolean {
        return Settings.Global.getInt(
            context.contentResolver,
            Settings.Global.DEVELOPMENT_SETTINGS_ENABLED, 0
        ) != 0
    }

    /** ✅ Detect Mock Location Apps */
    fun isMockLocationEnabled(context: Context): Boolean {
        val locationManager =
            context.getSystemService(Context.LOCATION_SERVICE) as LocationManager
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                // API 31+
                locationManager.isLocationEnabled && locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)
            } else {
                Settings.Secure.getString(
                    context.contentResolver,
                    Settings.Secure.ALLOW_MOCK_LOCATION
                ) != "0"
            }
        } catch (e: Exception) {
            false
        }
    }

    /** ✅ Detect Root Access */
    fun isDeviceRooted(): Boolean {
        val paths = arrayOf(
            "/system/app/Superuser.apk",
            "/system/xbin/su",
            "/system/bin/su",
            "/sbin/su"
        )
        return paths.any { File(it).exists() }
    }

    /** ✅ Detect Emulator */
    fun isEmulator(): Boolean {
        return (Build.FINGERPRINT.startsWith("generic")
                || Build.FINGERPRINT.lowercase().contains("vbox")
                || Build.MODEL.contains("google_sdk")
                || Build.MODEL.lowercase().contains("emulator")
                || Build.HARDWARE.contains("ranchu")
                || Build.MANUFACTURER.contains("Genymotion"))
    }

    /** ✅ Detect VPN usage */
    fun isVpnActive(): Boolean {
        return try {
            NetworkInterface.getNetworkInterfaces().toList()
                .any { it.name.lowercase().contains("tun") || it.name.lowercase().contains("ppp") }
        } catch (e: Exception) {
            false
        }
    }
}