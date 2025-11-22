package com.yourpackage

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.example.utils.SecurityUtils

class MainActivity: FlutterActivity() {
    private val CHANNEL = "security_utils"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "checkSecurity" -> {
                        val context = this.applicationContext
                        val map = mapOf(
                            "developerOptions" to SecurityUtils.isDeveloperOptionsEnabled(context),
                            "mockLocation" to SecurityUtils.isMockLocationEnabled(context),
                            "rooted" to SecurityUtils.isDeviceRooted(),
                            "emulator" to SecurityUtils.isEmulator(),
                            "vpn" to SecurityUtils.isVpnActive()
                        )
                        result.success(map)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
