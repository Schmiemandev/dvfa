package com.schmiemandev.dvfa

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity is required by the local_auth plugin (BiometricPrompt).
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SecurityChecks.CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isDeviceCompromised" ->
                        result.success(SecurityChecks.isDeviceCompromised(applicationContext))
                    else -> result.notImplemented()
                }
            }
    }
}
