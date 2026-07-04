package com.basirah.basirah

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Adds a single native method channel, `basirah/privacy_screen`, used by
 * [PrivacyScreenService] (see lib/core/security/privacy_screen_service.dart)
 * to toggle `FLAG_SECURE` so Basirah's content is hidden from the recents
 * / app-switcher preview and screenshots are blocked while the setting is
 * enabled (plan section 4.12, "Additional Android privacy").
 */
class MainActivity : FlutterActivity() {
    private val privacyScreenChannel = "basirah/privacy_screen"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, privacyScreenChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecureFlag" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        if (enabled) {
                            window.setFlags(
                                WindowManager.LayoutParams.FLAG_SECURE,
                                WindowManager.LayoutParams.FLAG_SECURE
                            )
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
